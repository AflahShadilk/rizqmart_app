import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/domain/usecase/main/dashboard/get_product_usecase.dart';
import 'dash_event.dart';
import 'dash_state.dart';

class DashBloc extends Bloc<DashEvent, DashState> {
  final GetProductUsecase usecase;
  StreamSubscription<Either<Failure, List<ProductEntities>>>? subscription;
  int _generation = 0;
  DashBloc({required this.usecase}) : super(const DashInitialState()) {
    on<LoadingProductsEvent>(loadingProduct);
    on<LoadedProductEvent>((event, emit) {
      if (event.generation == null || event.generation == _generation) {
        emit(LoadedProductState(event.products));
      }
    });
    on<ErrorLoadingProductEvent>((event, emit) {
      if (event.generation == null || event.generation == _generation) {
        emit(FailureLoadingProductState(event.message));
      }
    });
    on<ResetDashboardEvent>((event, emit) async {
      _generation++;
      final current = subscription;
      subscription = null;
      emit(const DashInitialState());
      await current?.cancel();
    });
  }

  Future<void> loadingProduct(
      LoadingProductsEvent event, Emitter<DashState> emit) async {
    final generation = ++_generation;
    final current = subscription;
    subscription = null;
    emit(const LoadingProductState());
    await current?.cancel();
    if (generation != _generation || isClosed) return;
    try {
      subscription = usecase().listen((result) {
        if (isClosed) return;
        result.fold(
            (failure) => add(ErrorLoadingProductEvent(failure.message,
                generation: generation)),
            (products) =>
                add(LoadedProductEvent(products, generation: generation)));
      }, onError: (Object error, StackTrace stack) {
        if (!isClosed) {
          add(ErrorLoadingProductEvent(
              'Unable to load products. Please try again.',
              generation: generation));
        }
      });
    } catch (_) {
      if (!emit.isDone) {
        emit(const FailureLoadingProductState(
            'Unable to load products. Please try again.'));
      }
    }
  }

  @override
  Future<void> close() async {
    _generation++;
    await subscription?.cancel();
    return super.close();
  }
}
