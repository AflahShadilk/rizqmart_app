import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_state.dart';
import 'auto_scrolling_coupon_list.dart';

class ExclusiveOffersSection extends StatelessWidget {
  final List<ProductEntities> products;
  const ExclusiveOffersSection({super.key, this.products = const []});
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AvailableCouponCubit, AvailableCouponState>(
        builder: (context, state) {
          final now = DateTime.now();
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Available offers',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                if (state is AvailableCouponLoading ||
                    state is AvailableCouponInitial)
                  const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                          child: CircularProgressIndicator(
                              semanticsLabel: 'Loading offers')))
                else if (state is AvailableCouponLoaded) ...[
                  Builder(builder: (context) {
                    final coupons = state.coupons
                        .where((coupon) =>
                            coupon.isActive &&
                            coupon.expiryDate.isAfter(now) &&
                            coupon.usageLimit > 0 &&
                            ((coupon.percentage > 0 &&
                                    coupon.percentage <= 100) ||
                                (coupon.percentage == 0 && coupon.amount > 0)))
                        .toList();
                    return coupons.isEmpty
                        ? const Text('No offers available right now.')
                        : AutoScrollingCouponList(
                            coupons: coupons, products: products);
                  }),
                ] else ...[
                  const Text('Offers are unavailable right now.'),
                  Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                          onPressed: () => context
                              .read<AvailableCouponCubit>()
                              .loadCoupons(),
                          child: const Text('Retry offers'))),
                ],
              ]);
        },
      );
}
