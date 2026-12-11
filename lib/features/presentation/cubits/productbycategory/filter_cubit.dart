import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_state.dart';

/// Cubit holding the selected category, search, filters and sort while browsing.
class FilterCubit extends Cubit<FilterState> {
  FilterCubit({String? category})
      : super(FilterState(selectedCategory: category));

  void applyFilter(String? brand, String? category, String? variant) {
    emit(state.copyWith(
        selectedBrand: () => brand,
        selectedCategory: () => category,
        selectedVariant: () => variant));
  }

  void applyFilters(FilterState filters) {
    emit(state.copyWith(
        selectedBrand: () => filters.selectedBrand,
        selectedVariant: () => filters.selectedVariant,
        inStockOnly: filters.inStockOnly,
        offersOnly: filters.offersOnly));
  }

  /// Brand and pack-size options belong to a category, so they are reset when
  /// the category changes. Availability, offers, sort and search still apply.
  void selectCategory(String category) {
    if (category == state.selectedCategory) return;
    emit(state.copyWith(
        selectedCategory: () => category,
        selectedBrand: () => null,
        selectedVariant: () => null));
  }

  void setSort(ProductSort sort) => emit(state.copyWith(sort: sort));

  void search(String query) => emit(state.copyWith(query: query.trim()));

  void removeBrand() => emit(state.copyWith(selectedBrand: () => null));

  void removeVariant() => emit(state.copyWith(selectedVariant: () => null));

  void setInStockOnly(bool value) => emit(state.copyWith(inStockOnly: value));

  void setOffersOnly(bool value) => emit(state.copyWith(offersOnly: value));

  void clearFilter() {
    emit(FilterState(
        selectedCategory: state.selectedCategory,
        sort: state.sort,
        query: state.query));
  }
}
