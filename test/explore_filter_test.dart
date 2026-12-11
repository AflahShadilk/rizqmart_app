import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/presentation/bloc/main/explore/explore_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/explore/explore_state.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/catalog_filter.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_state.dart';
import 'helpers/explore_test_app.dart';

void main() {
  final products = ExploreFixtureRepository().products;
  List<String> ids(FilterState filters) =>
      filterCatalog(products, filters).map((item) => item.product.id).toList();

  test('category options keep collection order, count products and add legacy',
      () {
    final options = categoryOptions(exploreCategories, products);
    expect(options.map((option) => option.name),
        ['Fruits', 'Dairy', 'Bakery', 'Snacks']);
    expect(options.map((option) => option.productCount), [3, 1, 0, 1]);
  });

  test('category match is trimmed and case-insensitive', () {
    expect(ids(const FilterState(selectedCategory: 'FRUITS')),
        ['apple', 'banana', 'mango']);
    expect(ids(const FilterState(selectedCategory: 'Bakery')), isEmpty);
  });

  test('brand, pack size, stock, offer and search filters combine', () {
    const fruits = FilterState(selectedCategory: 'Fruits');
    expect(ids(fruits.copyWith(selectedBrand: () => 'Orchard')),
        ['apple', 'mango']);
    final kg =
        filterCatalog(products, fruits.copyWith(selectedVariant: () => '1 kg'));
    expect(kg.map((item) => (item.product.id, item.variantIndex)),
        [('apple', 1), ('mango', 0)]);
    expect(ids(fruits.copyWith(inStockOnly: true)), ['apple', 'banana']);
    expect(ids(fruits.copyWith(offersOnly: true)), ['apple']);
    expect(
        ids(fruits.copyWith(selectedVariant: () => '1 kg', inStockOnly: true)),
        isEmpty);
    expect(ids(fruits.copyWith(query: 'tropic')), ['banana']);
    expect(ids(const FilterState(query: 'snacks')), ['chips']);
  });

  test('sorts use real price, discount and reviewed ratings', () {
    const fruits = FilterState(selectedCategory: 'Fruits');
    expect(ids(fruits.copyWith(sort: ProductSort.priceLowToHigh)),
        ['banana', 'apple', 'mango']);
    expect(ids(fruits.copyWith(sort: ProductSort.priceHighToLow)),
        ['mango', 'apple', 'banana']);
    expect(ids(fruits.copyWith(sort: ProductSort.discount)),
        ['apple', 'banana', 'mango']);
    expect(ids(fruits.copyWith(sort: ProductSort.rating)),
        ['banana', 'apple', 'mango']);
  });

  test('options come from loaded products only', () {
    final fruits = productsInCategory(products, 'Fruits');
    expect(brandOptions(fruits), ['Orchard', 'Tropic']);
    expect(variantOptions(fruits), ['1 dozen', '1 kg', '500 g']);
  });

  test('category change resets category-specific filters only', () {
    final cubit = FilterCubit(category: 'Fruits')
      ..applyFilters(const FilterState(
          selectedBrand: 'Orchard',
          selectedVariant: '1 kg',
          inStockOnly: true,
          offersOnly: true))
      ..setSort(ProductSort.priceLowToHigh)
      ..search('  apple ');
    expect(cubit.state.activeFilterCount, 4);
    cubit.selectCategory('Dairy');
    expect(cubit.state.selectedCategory, 'Dairy');
    expect(cubit.state.selectedBrand, isNull);
    expect(cubit.state.selectedVariant, isNull);
    expect(cubit.state.inStockOnly, isTrue);
    expect(cubit.state.offersOnly, isTrue);
    expect(cubit.state.sort, ProductSort.priceLowToHigh);
    expect(cubit.state.query, 'apple');
    cubit.clearFilter();
    expect(cubit.state.activeFilterCount, 0);
    expect(cubit.state.selectedCategory, 'Dairy');
    expect(cubit.state.sort, ProductSort.priceLowToHigh);
    cubit.close();
  });

  test('explore load errors become a retryable failure', () async {
    final repository = ExploreFixtureRepository()..throwError = true;
    final bloc = exploreBloc(repository);
    bloc.add(GetAllProductsEvent());
    await expectLater(bloc.stream,
        emitsInOrder([isA<ExploreLoadingState>(), isA<ExploreFailureState>()]));
    repository
      ..throwError = false
      ..failure = const NetworkFailure('offline');
    bloc.add(GetAllProductsEvent());
    await expectLater(bloc.stream,
        emitsInOrder([isA<ExploreLoadingState>(), isA<ExploreFailureState>()]));
    repository.failure = null;
    bloc.add(GetAllProductsEvent());
    await expectLater(bloc.stream,
        emitsInOrder([isA<ExploreLoadingState>(), isA<ExploreLoadedState>()]));
    await bloc.close();
  });
}
