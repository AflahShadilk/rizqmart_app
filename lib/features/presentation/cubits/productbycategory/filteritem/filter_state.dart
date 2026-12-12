class FiltersState {
  final String? selectedBrand;
  final String? selectedCategory;
  final String? selectedVariant;
  final bool inStockOnly;
  final bool offersOnly;

  const FiltersState({
    this.selectedBrand,
    this.selectedCategory,
    this.selectedVariant,
    this.inStockOnly = false,
    this.offersOnly = false,
  });

  bool get hasActiveFilters =>
      selectedBrand != null ||
      selectedCategory != null ||
      selectedVariant != null ||
      inStockOnly ||
      offersOnly;
}
