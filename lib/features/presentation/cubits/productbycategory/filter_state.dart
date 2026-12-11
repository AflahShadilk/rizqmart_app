enum ProductSort {
  featured('Featured'),
  priceLowToHigh('Price: low to high'),
  priceHighToLow('Price: high to low'),
  discount('Biggest discount'),
  rating('Top rated');

  final String label;
  const ProductSort(this.label);
}

/// Category selection, search, filters and sort for category browsing.
class FilterState {
  final String? selectedBrand;
  final String? selectedCategory;
  final String? selectedVariant;
  final bool inStockOnly;
  final bool offersOnly;
  final ProductSort sort;
  final String query;

  const FilterState({
    this.selectedBrand,
    this.selectedCategory,
    this.selectedVariant,
    this.inStockOnly = false,
    this.offersOnly = false,
    this.sort = ProductSort.featured,
    this.query = '',
  });

  int get activeFilterCount => [
        selectedBrand != null,
        selectedVariant != null,
        inStockOnly,
        offersOnly,
      ].where((active) => active).length;

  bool get hasActiveFilters => activeFilterCount > 0;

  FilterState copyWith({
    String? Function()? selectedBrand,
    String? Function()? selectedCategory,
    String? Function()? selectedVariant,
    bool? inStockOnly,
    bool? offersOnly,
    ProductSort? sort,
    String? query,
  }) =>
      FilterState(
        selectedBrand:
            selectedBrand == null ? this.selectedBrand : selectedBrand(),
        selectedCategory: selectedCategory == null
            ? this.selectedCategory
            : selectedCategory(),
        selectedVariant:
            selectedVariant == null ? this.selectedVariant : selectedVariant(),
        inStockOnly: inStockOnly ?? this.inStockOnly,
        offersOnly: offersOnly ?? this.offersOnly,
        sort: sort ?? this.sort,
        query: query ?? this.query,
      );
}
