import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';

class ProductTitleSection extends StatelessWidget {
  final ShowProductEntities product;

  const ProductTitleSection({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rated =
        product.reviewCount > 0 && product.rating > 0 && product.rating <= 5;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (product.brand.trim().isNotEmpty)
        Text(product.brand,
            style: theme.textTheme.labelLarge
                ?.copyWith(color: theme.colorScheme.primary)),
      const SizedBox(height: AppSpacing.xs),
      Text(product.name,
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700)),
      if (rated) ...[
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          label:
              'Rated ${product.rating.toStringAsFixed(1)} out of 5 from ${product.reviewCount} ${product.reviewCount == 1 ? 'review' : 'reviews'}',
          excludeSemantics: true,
          child: Row(children: [
            Icon(Icons.star_rounded,
                size: 20, color: theme.colorScheme.tertiary),
            const SizedBox(width: AppSpacing.xs),
            Text(product.rating.toStringAsFixed(1),
                style: theme.textTheme.labelLarge),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                  '(${product.reviewCount} ${product.reviewCount == 1 ? 'review' : 'reviews'})',
                  style: theme.textTheme.bodySmall),
            ),
          ]),
        ),
      ],
    ]);
  }
}
