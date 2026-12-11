import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filteritem/filter_state.dart';

/// Draft filter choices in the filter sheet until the user applies them.
class FiltersCubit extends Cubit<FiltersState> {
  FiltersCubit({
    String? initialBrand,
    String? initialCategory,
    String? initialVariant,
    bool inStockOnly = false,
    bool offersOnly = false,
  }) : super(FiltersState(
          selectedBrand: initialBrand,
          selectedCategory: initialCategory,
          selectedVariant: initialVariant,
          inStockOnly: inStockOnly,
          offersOnly: offersOnly,
        ));

  void _update({
    String? Function()? brand,
    String? Function()? category,
    String? Function()? variant,
    bool? inStockOnly,
    bool? offersOnly,
  }) {
    emit(FiltersState(
      selectedBrand: brand == null ? state.selectedBrand : brand(),
      selectedCategory: category == null ? state.selectedCategory : category(),
      selectedVariant: variant == null ? state.selectedVariant : variant(),
      inStockOnly: inStockOnly ?? state.inStockOnly,
      offersOnly: offersOnly ?? state.offersOnly,
    ));
  }

  void updateBrand(String? brand) => _update(brand: () => brand);

  void updateCategory(String? category) => _update(category: () => category);

  void updateVariant(String? variant) => _update(variant: () => variant);

  void updateInStockOnly(bool value) => _update(inStockOnly: value);

  void updateOffersOnly(bool value) => _update(offersOnly: value);

  void clearAll() {
    emit(const FiltersState());
  }
}
