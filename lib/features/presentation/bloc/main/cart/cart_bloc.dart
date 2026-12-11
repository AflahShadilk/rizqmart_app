import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/add_to_cart_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/clear_cart_item_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/decreament_cart_item_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/get_cart_items_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/increment_cart_item_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/remove_from_cart_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/update_cartitem_quantity_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';

/// Business logic managing the user's shopping cart, handling additions, updates, and removals.
class CartBloc extends Bloc<CartEvent, CartState> {
  StreamSubscription<Object?>? _cartSubscription;
  int _cartGeneration = 0;
  CartLoadedState? _lastLoaded;
  final GetCartItemsUsecase getCartItemsUsecase;
  final AddToCartUsecase addToCartUsecase;
  final RemoveFromCartUsecase removeFromCartUsecase;
  final UpdateCartitemQuantityUsecase updateCartitemQuantityUsecase;
  final IncrementCartItemUsecase incrementCartItemUsecase;
  final DecreamentCartItemUsecase decreamentCartItemUsecase;
  final ClearCartItemUsecase clearCartItemUsecase;

  CartBloc({
    required this.getCartItemsUsecase,
    required this.addToCartUsecase,
    required this.removeFromCartUsecase,
    required this.updateCartitemQuantityUsecase,
    required this.incrementCartItemUsecase,
    required this.decreamentCartItemUsecase,
    required this.clearCartItemUsecase,
  }) : super(CartInitialState()) {
    on<GetCartItemsEvent>(onGetCartItems);
    on<ResetCartSessionEvent>((event, emit) async {
      _cartGeneration++;
      final subscription = _cartSubscription;
      _cartSubscription = null;
      _lastLoaded = null;
      emit(const CartEmptyState());
      await subscription?.cancel();
    });
    on<CartStreamChangedEvent>((event, emit) {
      if (event.generation != _cartGeneration) return;
      final state = event.state;
      if (state is CartLoadedState) _lastLoaded = state;
      if (state is CartEmptyState) _lastLoaded = null;
      emit(state);
    });
    on<AddToCartEvent>(onAddToCart);
    on<RemoveFromCartEvent>(onRemoveFromCart);
    on<UpdateQuantityEvent>(onUpdateQuantity);
    on<IncrementQuantityEvent>(onIncrementQuantity);
    on<DecrementQuantityEvent>(onDecrementQuantity);
    on<ClearCartEvent>(onClearCart);
  }

  Future<void> onGetCartItems(
      GetCartItemsEvent event, Emitter<CartState> emit) async {
    final generation = ++_cartGeneration;
    final subscription = _cartSubscription;
    _cartSubscription = null;
    _lastLoaded = null;
    emit(const CartLoadingState());
    await subscription?.cancel();
    if (generation != _cartGeneration || isClosed) return;
    _cartSubscription = getCartItemsUsecase().listen(
      (result) {
        if (isClosed) return;
        final state = result.fold<CartState>(
          (failure) => CartErrorState(message: failure.message),
          (items) => items.isEmpty
              ? const CartEmptyState()
              : CartLoadedState.fromItems(items),
        );
        add(CartStreamChangedEvent(generation, state));
      },
      onError: (Object error, StackTrace stack) {
        if (!isClosed) {
          add(CartStreamChangedEvent(
              generation, CartErrorState(message: error.toString())));
        }
      },
    );
  }

  @override
  Future<void> close() async {
    _cartGeneration++;
    await _cartSubscription?.cancel();
    return super.close();
  }

  /// Reports a failed cart action, then restores the last items so pages
  /// that render the cart keep showing it.
  void _fail(Emitter<CartState> emit, String message) {
    emit(CartErrorState(message: message));
    final last = _lastLoaded;
    if (last != null) emit(last);
  }

  Future<void> onAddToCart(
      AddToCartEvent event, Emitter<CartState> emit) async {
    final result = await addToCartUsecase.call(event.productId, event.item);
    result.fold(
      (failure) => _fail(emit, 'Failed to add to cart: ${failure.message}'),
      (_) => null, // Success is handled by the stream
    );
  }

  Future<void> onRemoveFromCart(
      RemoveFromCartEvent event, Emitter<CartState> emit) async {
    final result = await removeFromCartUsecase.call(event.cartItemId);
    result.fold(
      (failure) =>
          _fail(emit, 'Failed to remove from cart: ${failure.message}'),
      (_) => null,
    );
  }

  Future<void> onUpdateQuantity(
      UpdateQuantityEvent event, Emitter<CartState> emit) async {
    final result =
        await updateCartitemQuantityUsecase.call(event.cartItemId, event.count);
    result.fold(
      (failure) => _fail(emit, 'Failed to update: ${failure.message}'),
      (_) => null,
    );
  }

  Future<void> onIncrementQuantity(
      IncrementQuantityEvent event, Emitter<CartState> emit) async {
    final result = await incrementCartItemUsecase.call(event.cartItemId);
    result.fold(
      (failure) => _fail(emit, 'Failed to increment: ${failure.message}'),
      (_) => null,
    );
  }

  Future<void> onDecrementQuantity(
      DecrementQuantityEvent event, Emitter<CartState> emit) async {
    final result = await decreamentCartItemUsecase.call(event.cartItemId);
    result.fold(
      (failure) => _fail(emit, 'Failed to decrement: ${failure.message}'),
      (_) => null,
    );
  }

  Future<void> onClearCart(
      ClearCartEvent event, Emitter<CartState> emit) async {
    final result = await clearCartItemUsecase.call();
    result.fold(
      (failure) => _fail(emit, 'Failed to clear cart: ${failure.message}'),
      (_) => emit(const CartEmptyState()),
    );
  }
}
