import 'package:equatable/equatable.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_engine.dart';

/// Base abstract class defining the shopping cart's data and UI state.
abstract class CartState extends Equatable {
  const CartState();
  @override
  List<Object?> get props => [];
}

class CartInitialState extends CartState {
  const CartInitialState();
}

class CartLoadingState extends CartState {
  const CartLoadingState();
}

class CartLoadedState extends CartState {
  final List<CartEntities> items;
  final double totalAmount;
  final int totalItems;

  const CartLoadedState(
      {required this.items,
      required this.totalAmount,
      required this.totalItems});
  @override
  List<Object?> get props => [items, totalAmount, totalItems];

  /// Totals use the coupon engine's item pricing so the cart and checkout
  /// always agree.
  factory CartLoadedState.fromItems(List<CartEntities> items) =>
      CartLoadedState(
          items: items,
          totalAmount: CouponEngine.calculateCartSubtotal(items),
          totalItems: items.fold(0, (sum, item) => sum + item.count));

  bool get isEmpty => items.isEmpty;

  int get itemCount => items.length;
}

class CartEmptyState extends CartState {
  const CartEmptyState();
}

class CartErrorState extends CartState {
  final String message;
  const CartErrorState({required this.message});
  @override
  List<Object?> get props => [message];
}

class CartSuccessState extends CartState {
  final String messaage;
  const CartSuccessState({required this.messaage});
  @override
  List<Object?> get props => [messaage];
}
