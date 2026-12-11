import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/domain/entities/main/wish_list_entities.dart';
import 'package:rizqmart/features/domain/usecase/main/wishlist/add_to_wish_list_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wishlist/delete_frm_wish_list_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wishlist/get_all_wish_list_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wishlist/wish_list_toggle_usecase.dart';
import 'wish_list_event.dart';
import 'wish_list_state.dart';

class WishListBloc extends Bloc<WishListEvent, WishListState> {
  final AddToWishListUsecase addToWishListUsecase;
  final DeleteFrmWishListUsecase deleteFrmWishListUsecase;
  final GetAllWishListUsecase getAllWishListUsecase;
  final WishListToggleUsecase wishListToggleUsecase;
  StreamSubscription<Either<Failure, List<WishListEntities>>>? _subscription;
  int _generation = 0;
  List<WishListEntities> _items = [];
  final _pending = <String, Object>{};

  WishListBloc(
      {required this.addToWishListUsecase,
      required this.deleteFrmWishListUsecase,
      required this.getAllWishListUsecase,
      required this.wishListToggleUsecase})
      : super(InitializeWishListState([])) {
    on<GetAllWishListEvent>((event, emit) async {
      final generation = ++_generation;
      final current = _subscription;
      _subscription = null;
      emit(LoadingWishListState());
      await current?.cancel();
      if (generation != _generation || isClosed) return;
      try {
        _subscription = getAllWishListUsecase().listen((result) {
          if (isClosed) return;
          result.fold(
              (failure) =>
                  add(WishListStreamEvent(generation, error: failure.message)),
              (items) => add(WishListStreamEvent(generation, items: items)));
        }, onError: (Object error, StackTrace stack) {
          if (!isClosed) {
            add(WishListStreamEvent(generation,
                error: 'Unable to load wishlist'));
          }
        });
      } catch (_) {
        if (!emit.isDone) emit(FailureWishListState('Unable to load wishlist'));
      }
    });
    on<WishListStreamEvent>((event, emit) {
      if (event.generation != _generation) return;
      if (event.error != null) {
        emit(FailureWishListState(event.error!));
        emit(LoadedWishListState(_items));
        return;
      }
      _items = List.unmodifiable(event.items ?? const []);
      emit(LoadedWishListState(_items));
    });
    on<ResetWishListEvent>((event, emit) async {
      _generation++;
      _items = [];
      _pending.clear();
      final current = _subscription;
      _subscription = null;
      emit(InitializeWishListState([]));
      await current?.cancel();
    });
    on<ToggleWishListEvent>((event, emit) => _change(
        event.productId,
        () => wishListToggleUsecase(
            event.productId,
            WishListEntities(
                id: event.productId,
                name: event.name,
                brand: event.brand,
                variantDetails: event.variantDetails,
                variantIndex: event.variantIndex,
                userId: event.userId)),
        emit));
    on<AddtoWishListEvent>((event, emit) => _change(event.productId,
        () => addToWishListUsecase(event.productId, event.item), emit));
    on<DeleteWishListEvent>((event, emit) => _change(event.productId,
        () => deleteFrmWishListUsecase(event.productId), emit));
  }

  Future<void> _change(
      String id,
      Future<Either<Failure, void>> Function() operation,
      Emitter<WishListState> emit) async {
    if (_pending.containsKey(id)) return;
    final token = Object();
    _pending[id] = token;
    final generation = _generation;
    try {
      final result = await operation();
      if (generation != _generation || emit.isDone) return;
      result.fold((failure) {
        emit(FailureWishListState(failure.message));
        emit(LoadedWishListState(_items));
      }, (_) {
        if (_subscription == null) add(GetAllWishListEvent());
      });
    } catch (_) {
      if (generation == _generation && !emit.isDone) {
        emit(FailureWishListState('Unable to update wishlist'));
        emit(LoadedWishListState(_items));
      }
    } finally {
      if (_pending[id] == token) _pending.remove(id);
    }
  }

  @override
  Future<void> close() async {
    _generation++;
    await _subscription?.cancel();
    return super.close();
  }
}
