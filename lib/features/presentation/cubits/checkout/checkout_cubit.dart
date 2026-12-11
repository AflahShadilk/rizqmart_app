import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/entities/main/address_entities.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/coupon_entity.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/repositories/main/user_profile_repository.dart';
import 'package:rizqmart/features/domain/utils/address/delivery_address.dart';
import 'package:rizqmart/features/presentation/cubits/checkout/checkout_calculation_state.dart';
import 'package:rizqmart/features/presentation/cubits/checkout/checkout_state.dart';

/// Holds the checkout choices (address, notes) and builds the pending order
/// handed to the payment page.
class CheckoutCubit extends Cubit<CheckoutState> {
  final UserProfileRepository profiles;
  final FirebaseAuth auth;

  static const String deliveryMethod = 'Standard delivery';
  static const int notesMaxLength = 200;

  CheckoutCubit({required this.profiles, required this.auth})
      : super(const CheckoutState());

  /// Keeps the chosen address in sync with the saved list: refreshes it after
  /// an edit, and falls back to the default (or first) address when it is
  /// missing or was deleted.
  void syncAddresses(List<AddressEntities> addresses) {
    final current = state.address;
    final match = current == null
        ? null
        : addresses.where((a) => a.id == current.id).firstOrNull;
    final next = match ??
        addresses.where((a) => a.isDefault).firstOrNull ??
        addresses.firstOrNull;
    if (next != current) emit(state.copyWith(address: () => next));
  }

  void selectAddress(AddressEntities address) =>
      emit(state.copyWith(address: () => address, error: () => null));

  void setNotes(String notes) =>
      emit(state.copyWith(deliveryNotes: notes.trim()));

  void clearError() => emit(state.copyWith(error: () => null));

  /// Returns null (with [CheckoutState.error] set) when the order cannot be
  /// prepared. Payment method is chosen on the payment page.
  Future<OrderEntities?> prepareOrder({
    required List<CartEntities> items,
    required CheckoutCalculationState totals,
    CouponEntity? coupon,
  }) async {
    if (state.preparing) return null;
    final user = auth.currentUser;
    final address = state.address;
    if (user == null) {
      emit(state.copyWith(error: () => 'Please sign in again to continue.'));
      return null;
    }
    if (address == null) {
      emit(state.copyWith(error: () => 'Add a delivery address to continue.'));
      return null;
    }
    emit(state.copyWith(preparing: true, error: () => null));

    var name = user.displayName ?? 'Customer';
    String? email = user.email;
    String? phone;
    final profile = await profiles.getUserProfile(user.uid);
    profile.fold((_) {}, (p) {
      if (p.name.trim().isNotEmpty) name = p.name;
      if (p.email.trim().isNotEmpty) email = p.email;
      if (p.phoneNumber?.trim().isNotEmpty ?? false) phone = p.phoneNumber;
    });
    if (isClosed) return null;

    final hasCoupon = coupon != null && totals.couponId == coupon.id;
    final order = OrderEntities(
      orderId: '',
      userId: user.uid,
      items: items,
      subtotal: totals.subtotal,
      deliveryFee: totals.deliveryFee,
      discount: totals.totalSavings + totals.couponDiscount,
      totalCost: totals.totalCost,
      deliveryMethod: deliveryMethod,
      paymentMethod: '',
      promoCode: hasCoupon ? coupon.name : null,
      status: 'pending_payment',
      createdAt: DateTime.now(),
      deliveryAddress: formatDeliveryAddress(address),
      userName: name,
      userEmail: email,
      userPhone: phone ?? address.phoneNumber,
      deliveryNotes: state.deliveryNotes.isEmpty ? null : state.deliveryNotes,
      couponId: hasCoupon ? coupon.id : null,
      couponName: hasCoupon ? coupon.name : null,
      discountAmount: hasCoupon ? totals.couponDiscount : 0,
    );
    emit(state.copyWith(preparing: false));
    return order;
  }
}
