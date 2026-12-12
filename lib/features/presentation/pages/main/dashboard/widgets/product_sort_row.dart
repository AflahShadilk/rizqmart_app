import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_state.dart';

/// Orders products by their first pack's real price, discount or rating.
/// Products without a price go last; ties keep the catalogue order.
List<T> sortProducts<T extends ShowProductEntities>(
    List<T> products, ProductSort sort) {
  if (sort == ProductSort.featured) return products;
  double rating(T product) =>
      product.reviewCount > 0 && product.rating > 0 && product.rating <= 5
          ? product.rating
          : 0;
  final items = [
    for (var i = 0; i < products.length; i++)
      (products[i], VariantValues.of(products[i]), i)
  ];
  int byPrice(double? first, double? second, bool ascending) {
    if (first == null || second == null) {
      return first == null ? (second == null ? 0 : 1) : -1;
    }
    return ascending ? first.compareTo(second) : second.compareTo(first);
  }

  items.sort((a, b) {
    final result = switch (sort) {
      ProductSort.featured => 0,
      ProductSort.priceLowToHigh => byPrice(a.$2.price, b.$2.price, true),
      ProductSort.priceHighToLow => byPrice(a.$2.price, b.$2.price, false),
      ProductSort.discount => b.$2.discount.compareTo(a.$2.discount),
      ProductSort.rating => rating(b.$1).compareTo(rating(a.$1)),
    };
    return result != 0 ? result : a.$3.compareTo(b.$3);
  });
  return [for (final item in items) item.$1];
}

/// One-tap sort choices in a horizontally scrolling row of chips.
class ProductSortRow extends StatelessWidget {
  final ProductSort selected;
  final ValueChanged<ProductSort> onSelected;
  const ProductSortRow(
      {super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          for (final sort in ProductSort.values) ...[
            if (sort != ProductSort.values.first)
              const SizedBox(width: AppSpacing.sm),
            ChoiceChip(
              label: Text(sort.label),
              selected: sort == selected,
              showCheckmark: false,
              onSelected: (_) => onSelected(sort),
            ),
          ],
        ]),
      );
}
