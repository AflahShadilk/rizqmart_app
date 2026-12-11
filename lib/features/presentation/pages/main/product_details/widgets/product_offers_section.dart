import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/utils/coupon/usable_coupon.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_state.dart';

/// Coupons that can apply to this product. Eligibility and the discount
/// itself are still decided at checkout; nothing is applied here.
class ProductOffersSection extends StatelessWidget {
  final String productId;

  const ProductOffersSection({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<AvailableCouponCubit, AvailableCouponState>(
      builder: (context, state) {
        if (state is! AvailableCouponLoaded) return const SizedBox.shrink();
        final now = DateTime.now();
        final coupons = state.coupons
            .where((coupon) =>
                isUsableCoupon(coupon, now) &&
                (coupon.applicableProductIds.isEmpty ||
                    coupon.applicableProductIds.contains(productId)))
            .toList();
        if (coupons.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Offers', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final coupon in coupons)
            Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ListTile(
                leading: Icon(Icons.local_offer_outlined,
                    color: theme.colorScheme.primary),
                title:
                    Text('${couponDiscountLabel(coupon)} with ${coupon.name}'),
                subtitle: Text([
                  if (coupon.minOrderValue > 0)
                    'Min order ₹${coupon.minOrderValue.toStringAsFixed(0)}',
                  'Valid until ${DateFormat.yMMMd().format(coupon.expiryDate)}',
                  'Apply at checkout',
                ].join(' · ')),
              ),
            ),
        ]);
      },
    );
  }
}
