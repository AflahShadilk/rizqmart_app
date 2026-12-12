import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';

/// Pack sizes as selectable cards: size, price, and stock when sold out.
class ProductVariantSelector extends StatelessWidget {
  final ShowProductEntities product;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const ProductVariantSelector({
    super.key,
    required this.product,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Choose a pack size', style: theme.textTheme.titleMedium),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: List.generate(product.variantDetails.length, (index) {
          final values = VariantValues.of(product, index);
          final selected = index == selectedIndex;
          final soldOut = values.stock == 0;
          final unit =
              values.unit.isEmpty ? 'Option ${index + 1}' : values.unit;
          final price = values.price == null
              ? 'Price unavailable'
              : '₹${values.price!.toStringAsFixed(2)}';
          final muted = soldOut ? scheme.onSurfaceVariant : null;
          return Semantics(
            key: ValueKey('variant-$index'),
            button: true,
            selected: selected,
            label: [unit, price, if (soldOut) 'Out of stock'].join(', '),
            excludeSemantics: true,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              constraints: const BoxConstraints(minWidth: 96),
              decoration: BoxDecoration(
                color: selected ? scheme.primaryContainer : scheme.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                border: Border.all(
                    color: selected ? scheme.primary : scheme.outlineVariant,
                    width: selected ? 2 : 1),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.radius),
                  onTap: () => onSelected(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(unit,
                              style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700, color: muted)),
                          Text(price,
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: muted)),
                          if (soldOut)
                            Text('Out of stock',
                                style: theme.textTheme.labelSmall
                                    ?.copyWith(color: scheme.error)),
                        ]),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    ]);
  }
}
