import 'package:flutter/material.dart';
import 'package:rizqmart/features/domain/entities/main/coupon_entity.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'coupon_card.dart';

class AutoScrollingCouponList extends StatelessWidget {
  final List<CouponEntity> coupons;
  final List<ProductEntities> products;
  const AutoScrollingCouponList(
      {super.key, required this.coupons, this.products = const []});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: coupons
                .map((coupon) => Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: SizedBox(
                        width: constraints.maxWidth < 360
                            ? constraints.maxWidth
                            : 320,
                        child: CouponCard(coupon: coupon, products: products))))
                .toList(),
          )));
}
