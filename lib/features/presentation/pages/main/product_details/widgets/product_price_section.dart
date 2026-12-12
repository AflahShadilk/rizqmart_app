import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';

class ProductPriceSection extends StatelessWidget {
  final VariantValues values;

  const ProductPriceSection({super.key, required this.values});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final stock = values.stock;
    final price = values.price;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
              price == null
                  ? 'Price unavailable'
                  : '₹${price.toStringAsFixed(2)}',
              style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700, color: scheme.primary)),
          if (values.hasOffer) ...[
            Text('₹${values.mrp!.toStringAsFixed(2)}',
                semanticsLabel: 'MRP ₹${values.mrp!.toStringAsFixed(2)}',
                style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    decoration: TextDecoration.lineThrough)),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.sm)),
              child: Text('${values.discount.toStringAsFixed(0)}% off',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: scheme.onPrimaryContainer)),
            ),
          ],
        ],
      ),
      if (values.unit.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(values.unit, style: theme.textTheme.bodyMedium),
      ],
      const SizedBox(height: AppSpacing.sm),
      // Stock as a tonal status chip: red when sold out, green otherwise.
      DecoratedBox(
        decoration: BoxDecoration(
            color: stock == 0 ? scheme.errorContainer : scheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppSpacing.lg)),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(
                stock == null
                    ? Icons.help_outline
                    : stock == 0
                        ? Icons.remove_shopping_cart_outlined
                        : Icons.check_circle_outline,
                size: 16,
                color: stock == 0
                    ? scheme.onErrorContainer
                    : scheme.onPrimaryContainer),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                  stock == null
                      ? 'Availability unavailable'
                      : stock == 0
                          ? 'Out of stock'
                          : stock <= 5
                              ? 'Only $stock left'
                              : 'In stock',
                  style: theme.textTheme.labelLarge?.copyWith(
                      color: stock == 0
                          ? scheme.onErrorContainer
                          : scheme.onPrimaryContainer)),
            ),
          ]),
        ),
      ),
    ]);
  }
}
