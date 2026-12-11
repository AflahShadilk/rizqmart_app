import 'package:rizqmart/features/domain/entities/main/coupon_entity.dart';

/// Whether a coupon is active, unexpired, still has uses and has a valid
/// discount. Eligibility for a specific cart is still decided at checkout.
bool isUsableCoupon(CouponEntity coupon, DateTime now) =>
    coupon.isActive &&
    coupon.expiryDate.isAfter(now) &&
    coupon.usageLimit > 0 &&
    ((coupon.percentage > 0 && coupon.percentage <= 100) ||
        (coupon.percentage == 0 && coupon.amount > 0));

String couponDiscountLabel(CouponEntity coupon) => coupon.percentage > 0
    ? '${coupon.percentage.toStringAsFixed(0)}% off'
    : '₹${coupon.amount.toStringAsFixed(2)} off';
