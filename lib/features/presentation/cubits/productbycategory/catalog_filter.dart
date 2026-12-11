import 'package:rizqmart/features/domain/entities/main/explore_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_state.dart';

typedef CatalogItem = ({ExploreEntities product, int variantIndex});

typedef CategoryOption = ({String name, String imageUrl, int productCount});

String normaliseCategory(String value) => value.trim().toLowerCase();

bool matchesQuery(ExploreEntities product, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  return product.name.toLowerCase().contains(q) ||
      product.brand.toLowerCase().contains(q) ||
      product.category.toLowerCase().contains(q);
}

/// Categories from the categories collection, followed by any category that
/// only appears on products so legacy products remain reachable.
List<CategoryOption> categoryOptions(
    List<CategoryEntity> categories, List<ExploreEntities> products) {
  final counts = <String, int>{};
  final productNames = <String, String>{};
  for (final product in products) {
    final key = normaliseCategory(product.category);
    if (key.isEmpty || product.variantDetails.isEmpty) continue;
    counts[key] = (counts[key] ?? 0) + 1;
    productNames.putIfAbsent(key, () => product.category.trim());
  }
  final options = <CategoryOption>[];
  final seen = <String>{};
  for (final category in categories) {
    final key = normaliseCategory(category.categoryName);
    if (key.isEmpty || !seen.add(key)) continue;
    options.add((
      name: category.categoryName.trim(),
      imageUrl: category.logoUrl,
      productCount: counts[key] ?? 0
    ));
  }
  final legacy = productNames.keys.where((key) => !seen.contains(key)).toList()
    ..sort();
  for (final key in legacy) {
    options.add(
        (name: productNames[key]!, imageUrl: '', productCount: counts[key]!));
  }
  return options;
}

List<ExploreEntities> productsInCategory(
    List<ExploreEntities> products, String? category) {
  if (category == null) return products;
  final key = normaliseCategory(category);
  return products
      .where((product) => normaliseCategory(product.category) == key)
      .toList();
}

List<String> brandOptions(List<ExploreEntities> products) => products
    .map((product) => product.brand.trim())
    .where((brand) => brand.isNotEmpty)
    .toSet()
    .toList()
  ..sort();

List<String> variantOptions(List<ExploreEntities> products) => products
    .expand((product) => product.variantDetails)
    .map(VariantValues.variantLabel)
    .where((label) => label.isNotEmpty)
    .toSet()
    .toList()
  ..sort();

/// Applies the category, search, filters and sort to the full loaded catalog.
/// A product is shown once, using the first variant matching the pack-size
/// filter, so counts refer to products rather than variants.
List<CatalogItem> filterCatalog(
    List<ExploreEntities> products, FilterState filters) {
  final items = <(CatalogItem, VariantValues, int)>[];
  final inCategory = productsInCategory(products, filters.selectedCategory);
  for (var position = 0; position < inCategory.length; position++) {
    final product = inCategory[position];
    if (!matchesQuery(product, filters.query)) continue;
    if (filters.selectedBrand != null &&
        product.brand.trim() != filters.selectedBrand) {
      continue;
    }
    final index = filters.selectedVariant == null
        ? 0
        : product.variantDetails.indexWhere((variant) =>
            VariantValues.variantLabel(variant) == filters.selectedVariant);
    if (index < 0 || index >= product.variantDetails.length) continue;
    final values = VariantValues.of(product, index);
    if (filters.inStockOnly && (values.stock ?? 0) <= 0) continue;
    if (filters.offersOnly && !values.hasOffer) continue;
    items.add(((product: product, variantIndex: index), values, position));
  }

  int byPrice((CatalogItem, VariantValues, int) a,
      (CatalogItem, VariantValues, int) b, bool ascending) {
    final first = a.$2.price;
    final second = b.$2.price;
    if (first == null || second == null) {
      return first == null ? (second == null ? 0 : 1) : -1;
    }
    return ascending ? first.compareTo(second) : second.compareTo(first);
  }

  double rating(ExploreEntities product) =>
      product.reviewCount > 0 && product.rating > 0 && product.rating <= 5
          ? product.rating
          : 0;

  items.sort((a, b) {
    final result = switch (filters.sort) {
      ProductSort.featured => 0,
      ProductSort.priceLowToHigh => byPrice(a, b, true),
      ProductSort.priceHighToLow => byPrice(a, b, false),
      ProductSort.discount => b.$2.discount.compareTo(a.$2.discount),
      ProductSort.rating =>
        rating(b.$1.product).compareTo(rating(a.$1.product)),
    };
    return result != 0 ? result : a.$3.compareTo(b.$3);
  });
  return items.map((item) => item.$1).toList();
}
