import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';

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
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Choose a pack size', style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: List.generate(product.variantDetails.length, (index) {
          final values = VariantValues.of(product, index);
          final parts = [
            values.unit.isEmpty ? 'Option ${index + 1}' : values.unit,
            if (values.price != null) '₹${values.price!.toStringAsFixed(2)}',
            if (values.stock == 0) 'Out of stock',
          ];
          return ChoiceChip(
            label: Text(parts.join(' · ')),
            selected: index == selectedIndex,
            onSelected: (_) => onSelected(index),
          );
        }),
      ),
    ]);
  }
}
