import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/repositories/main/cart_repository.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/add_to_cart_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/clear_cart_item_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/decreament_cart_item_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/get_cart_items_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/increment_cart_item_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/remove_from_cart_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/update_cartitem_quantity_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';

typedef CartResult = Either<Failure, List<CartEntities>>;

class SessionRepository extends Fake implements CartRepository {
  final requested = StreamController<StreamController<CartResult>>.broadcast();
  final streams = <StreamController<CartResult>>[];
  int cancellations = 0;
  @override
  Stream<CartResult> getCartItems() {
    final controller =
        StreamController<CartResult>(onCancel: () => cancellations++);
    streams.add(controller);
    requested.add(controller);
    return controller.stream;
  }
}

void main() {
  test('one cart subscription, session reset and stale-event rejection',
      () async {
    final repo = SessionRepository();
    final bloc = CartBloc(
      getCartItemsUsecase: GetCartItemsUsecase(repo),
      addToCartUsecase: AddToCartUsecase(repo),
      removeFromCartUsecase: RemoveFromCartUsecase(repo),
      updateCartitemQuantityUsecase: UpdateCartitemQuantityUsecase(repo),
      incrementCartItemUsecase: IncrementCartItemUsecase(repo),
      decreamentCartItemUsecase: DecreamentCartItemUsecase(repo),
      clearCartItemUsecase: ClearCartItemUsecase(repo),
    );
    final firstRequested = repo.requested.stream.first;
    bloc.add(const GetCartItemsEvent());
    final first = await firstRequested;
    final firstEmpty =
        bloc.stream.firstWhere((state) => state is CartEmptyState);
    first.add(const Right([]));
    await firstEmpty;
    final secondRequested = repo.requested.stream.first;
    bloc.add(const GetCartItemsEvent());
    await secondRequested;
    expect(repo.cancellations, 1);
    final reset = bloc.stream.firstWhere((state) => state is CartEmptyState);
    bloc.add(const ResetCartSessionEvent());
    await reset;
    expect(repo.cancellations, 2);
    bloc.add(
        const CartStreamChangedEvent(1, CartErrorState(message: 'stale user')));
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, isA<CartEmptyState>());
    await bloc.close();
    for (final controller in repo.streams) {
      await controller.close();
    }
    await repo.requested.close();
  });
}
