import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/explore_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/explore/explore_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/explore/explore_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/explore/explore_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_state.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/catalog_filter.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_state.dart';
import 'package:rizqmart/features/presentation/pages/main/explore/filter_bottom_sheet.dart';
import 'package:rizqmart/features/presentation/pages/main/explore/widgets/category_sidebar.dart';
import 'package:rizqmart/features/presentation/pages/main/explore/widgets/discovery_filter_bar.dart';
import 'package:rizqmart/features/presentation/pages/main/explore/widgets/filtered_product_grid.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/responsive_wrapper.dart';
import 'package:rizqmart/features/presentation/widgets/search_helper/search_bar.dart';

class ProductByCategoryPage extends StatefulWidget {
  final String categoryName;
  final FirebaseAuth? auth;
  const ProductByCategoryPage(
      {super.key, required this.categoryName, this.auth});

  @override
  State<ProductByCategoryPage> createState() => _ProductByCategoryPageState();
}

class _ProductByCategoryPageState extends State<ProductByCategoryPage> {
  late final FilterCubit _filters =
      FilterCubit(category: widget.categoryName.trim());
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;
  List<ExploreEntities>? _products;
  List<CategoryEntity> _categories = const [];

  @override
  void initState() {
    super.initState();
    final explore = context.read<ExploreBloc>();
    if (explore.state is ExploreLoadedState) {
      _setCatalog(explore.state as ExploreLoadedState);
    }
    // The full catalog is loaded so the sidebar can switch categories without
    // another route or query.
    explore.add(GetAllProductsEvent());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _filters.close();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _setCatalog(ExploreLoadedState state) {
    _products = state.products;
    _categories = state.categories;
  }

  void _onSearch(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      _filters.search('');
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) _filters.search(query);
    });
  }

  void _selectCategory(String category) {
    _filters.selectCategory(category);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _clearAll() {
    _debounce?.cancel();
    _searchController.clear();
    _filters
      ..clearFilter()
      ..search('');
  }

  void _showError(String message) {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openFilters(List<ExploreEntities> categoryProducts) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FilterBottomSheet(
        brands: brandOptions(categoryProducts),
        variants: variantOptions(categoryProducts),
        initial: _filters.state,
        onApply: _filters.applyFilters,
      ),
    );
  }

  List<CategoryOption> _options(String? selected) {
    final options = categoryOptions(_categories, _products!);
    if (selected != null &&
        !options.any((option) =>
            normaliseCategory(option.name) == normaliseCategory(selected))) {
      return [(name: selected, imageUrl: '', productCount: 0), ...options];
    }
    return options;
  }

  Widget _results(FilterState filters) {
    final categoryProducts =
        productsInCategory(_products!, filters.selectedCategory);
    final items = filterCatalog(_products!, filters);
    final category = filters.selectedCategory ?? 'this category';
    final Widget body;
    if (categoryProducts.every((product) => product.variantDetails.isEmpty)) {
      body = AppStateView(
          icon: Icons.inventory_2_outlined,
          title: 'No products in $category yet',
          message: 'Choose another category or check back soon.');
    } else if (items.isEmpty) {
      body = AppStateView(
          icon: Icons.filter_alt_off_outlined,
          title: 'No matching products',
          message: 'Try removing a filter or changing your search.',
          actionLabel: 'Clear filters and search',
          onAction: _clearAll);
    } else {
      body = FilteredProductGrid(
          scrollKey: PageStorageKey('category-$category'),
          controller: _scrollController,
          items: items,
          auth: widget.auth);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      DiscoveryFilterBar(
          filters: filters,
          cubit: _filters,
          resultCount: items.length,
          onOpenFilters: () => _openFilters(categoryProducts)),
      const Divider(height: 1),
      Expanded(child: body),
    ]);
  }

  Widget _browser() => LayoutBuilder(builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        final useSidebar = constraints.maxWidth >= 360 && scale <= 1.3;
        return BlocBuilder<FilterCubit, FilterState>(
          bloc: _filters,
          builder: (context, filters) {
            final options = _options(filters.selectedCategory);
            return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SearchField(
                      controller: _searchController,
                      onChanged: _onSearch,
                      hint:
                          'Search in ${filters.selectedCategory ?? 'category'}',
                      padding: const EdgeInsets.fromLTRB(AppSpacing.lg,
                          AppSpacing.sm, AppSpacing.lg, AppSpacing.sm)),
                  if (!useSidebar) ...[
                    CategoryChipBar(
                        categories: options,
                        selected: filters.selectedCategory,
                        onSelected: _selectCategory),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  Expanded(
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (useSidebar)
                            CategorySidebar(
                                categories: options,
                                selected: filters.selectedCategory,
                                onSelected: _selectCategory,
                                width: constraints.maxWidth >= 600 ? 112 : 88),
                          Expanded(child: _results(filters)),
                        ]),
                  ),
                ]);
          },
        );
      });

  @override
  Widget build(BuildContext context) {
    return ResponsiveWrapper(
      child: MultiBlocListener(
        listeners: [
          BlocListener<CartBloc, CartState>(listener: (context, state) {
            if (state is CartErrorState) _showError(state.message);
          }),
          BlocListener<WishListBloc, WishListState>(listener: (context, state) {
            if (state is FailureWishListState) _showError(state.message);
          }),
        ],
        child: Scaffold(
          appBar: AppBar(
            title: BlocBuilder<FilterCubit, FilterState>(
              bloc: _filters,
              builder: (context, filters) =>
                  Text(filters.selectedCategory ?? widget.categoryName),
            ),
          ),
          body: BlocConsumer<ExploreBloc, ExploreState>(
            listener: (context, state) {
              if (state is ExploreLoadedState) {
                setState(() => _setCatalog(state));
              }
              if (state is ExploreFailureState && _products != null) {
                _showError(
                    'Unable to refresh products. Showing the last list.');
              }
            },
            builder: (context, state) {
              if (_products != null) return _browser();
              if (state is ExploreFailureState) {
                return AppStateView(
                    icon: Icons.cloud_off_outlined,
                    title: 'Unable to load products',
                    message: 'Please check your connection and try again.',
                    isError: true,
                    actionLabel: 'Retry',
                    onAction: () =>
                        context.read<ExploreBloc>().add(GetAllProductsEvent()));
              }
              return const Center(
                  child: CircularProgressIndicator(
                      semanticsLabel: 'Loading products'));
            },
          ),
        ),
      ),
    );
  }
}
