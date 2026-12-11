import 'package:flutter/material.dart';
import 'package:rizqmart/features/domain/entities/main/coupon_entity.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

class CouponCard extends StatelessWidget {
  final CouponEntity coupon;
  final List<ProductEntities> products;
  const CouponCard({super.key, required this.coupon, this.products = const []});

  String get _discount => coupon.percentage > 0
      ? '${coupon.percentage.toStringAsFixed(0)}% off'
      : '₹${coupon.amount.toStringAsFixed(2)} off';
  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _showTerms(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (coupon.imageurl.trim().isNotEmpty) ...[
                    ProductImage(
                        imageUrl: coupon.imageurl,
                        height: 88,
                        fallbackName: coupon.name),
                    const SizedBox(height: 12),
                  ],
                  Text(_discount,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(coupon.name,
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Text(
                      'Minimum eligible spend ₹${coupon.minOrderValue.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 8),
                  const Text('View offer details',
                      style: TextStyle(decoration: TextDecoration.underline)),
                ]),
          ),
        ),
      );

  void _showTerms(BuildContext context) {
    final eligible = products
        .where((p) =>
            coupon.applicableProductIds.isEmpty ||
            coupon.applicableProductIds.contains(p.id))
        .toList();
    final navigator = Navigator.of(context);
    showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (sheetContext) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(coupon.name,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Text(_discount),
                  Text(
                      'Minimum eligible spend ₹${coupon.minOrderValue.toStringAsFixed(2)}'),
                  Text(coupon.applicableProductIds.isEmpty
                      ? 'Applies to all products.'
                      : 'Applies to selected products.'),
                  Text(
                      'Expires ${coupon.expiryDate.day}/${coupon.expiryDate.month}/${coupon.expiryDate.year}'),
                  const SizedBox(height: 12),
                  const Text('Final eligibility is checked at checkout.'),
                  const SizedBox(height: 16),
                  if (eligible.isNotEmpty)
                    FilledButton(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          navigator.pushNamed(AppRoutes.allProduct,
                              arguments: eligible);
                        },
                        child: const Text('Browse eligible products'))
                  else
                    const Text(
                        'Eligible products are not available in this catalog.'),
                  TextButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('Close')),
                ])));
  }
}
