import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_review_button.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

/// One ordered product with the price it was bought at.
class OrderProductItem extends StatelessWidget {
  final CartEntities item;
  final String orderStatus;

  const OrderProductItem(
      {super.key, required this.item, required this.orderStatus});

  @override
  Widget build(BuildContext context) {
    final values = VariantValues.of(item, item.variantIndex);
    final unitPrice = orderUnitPrice(item);
    final details = [
      'Qty ${item.count}',
      if (values.unit.isNotEmpty) values.unit,
      if (unitPrice != null) '${rupees(unitPrice)} each',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductImage(
                imageUrl: values.image,
                width: 56,
                height: 56,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                fallbackName: item.name,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.ts.bodyLarge
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(details,
                        style: context.ts.bodySmall
                            ?.copyWith(color: context.cs.onSurfaceVariant)),
                    if (unitPrice != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(rupees(unitPrice * item.count),
                          style: context.ts.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (OrderProgress.of(orderStatus).isDelivered) ...[
            const SizedBox(height: AppSpacing.sm),
            OrderReviewButton(item: item),
          ],
        ],
      ),
    );
  }
}
