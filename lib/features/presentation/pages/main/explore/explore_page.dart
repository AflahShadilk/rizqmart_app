import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/explore_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/explore/explore_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/explore/explore_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/explore/explore_state.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/catalog_filter.dart';
import 'package:rizqmart/features/presentation/cubits/search_bar/search_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/search_bar/search_state.dart';
import 'package:rizqmart/features/presentation/pages/main/explore/widgets/explore_category_grid.dart';
import 'package:rizqmart/features/presentation/pages/main/explore/widgets/filtered_product_grid.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/responsive_wrapper.dart';
import 'package:rizqmart/features/presentation/widgets/search_helper/search_bar.dart';

class ExplorePage extends StatefulWidget {
  final FirebaseAuth? auth;
  const ExplorePage({super.key, this.auth});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  ExploreLoadedState? _catalog;

  @override
  void initState() {
    super.initState();
    context.read<ExploreBloc>().add(GetAllProductsEvent());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _search(String query) {
    context.read<SearchCubit>().search(
        query: query.trim(),
        matcher: (product, q) =>
            product is ExploreEntities && matchesQuery(product, q));
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      _search('');
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) _search(query);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    context.read<SearchCubit>().clearSearch();
  }

  void _retry() => context.read<ExploreBloc>().add(GetAllProductsEvent());

  Widget _searchResults(SearchState search) {
    final results = search is SearchReasultState
        ? search.filteredItems
            .whereType<ExploreEntities>()
            .where((product) => product.variantDetails.isNotEmpty)
            .map((product) => (product: product, variantIndex: 0))
            .toList()
        : <CatalogItem>[];
    if (search is! SearchReasultState) {
      return const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Searching'));
    }
    if (results.isEmpty) {
      return AppStateView(
          icon: Icons.search_off,
          title: 'No matching products',
          message: 'Try another product, brand or category.',
          actionLabel: 'Clear search',
          onAction: _clearSearch);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Semantics(
          liveRegion: true,
          child: Text(
              results.length == 1 ? '1 result' : '${results.length} results',
              style: Theme.of(context).textTheme.titleSmall),
        ),
      ),
      Expanded(
          child: FilteredProductGrid(
              scrollKey: const PageStorageKey('explore-search-results'),
              items: results,
              auth: widget.auth)),
    ]);
  }

  Widget _categories(ExploreLoadedState catalog) {
    final options = categoryOptions(catalog.categories, catalog.products);
    if (options.isEmpty) {
      return AppStateView(
          icon: Icons.category_outlined,
          title: 'No categories yet',
          message: 'Please check back soon.',
          actionLabel: 'Refresh',
          onAction: _retry);
    }
    return SingleChildScrollView(
      key: const PageStorageKey('explore-categories'),
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Shop by category', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        ExploreCategoryGrid(categories: options),
      ]),
    );
  }

  Widget _content(ExploreState state) {
    final catalog = _catalog;
    if (catalog == null) {
      if (state is ExploreFailureState) {
        return AppStateView(
            icon: Icons.cloud_off_outlined,
            title: 'Unable to load categories',
            message: 'Please check your connection and try again.',
            isError: true,
            actionLabel: 'Retry',
            onAction: _retry);
      }
      return const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading catalog'));
    }
    return BlocBuilder<SearchCubit, SearchState>(
      builder: (context, search) => _searchController.text.trim().isEmpty
          ? _categories(catalog)
          : _searchResults(search),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveWrapper(
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: BlocConsumer<ExploreBloc, ExploreState>(
                listener: (context, state) {
                  if (state is ExploreLoadedState) {
                    setState(() => _catalog = state);
                    context.read<SearchCubit>().setItems(state.products);
                    if (_searchController.text.trim().isNotEmpty) {
                      _search(_searchController.text);
                    }
                  }
                },
                builder: (context, state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                        child: Text('Explore',
                            style: Theme.of(context).textTheme.headlineSmall),
                      ),
                      SearchField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          hint: 'Search products, brands or categories'),
                      if (_catalog != null && state is ExploreFailureState)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg),
                          child: Row(children: [
                            Expanded(
                                child: Text(
                                    'Unable to refresh. Showing the last loaded catalog.',
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .error))),
                            TextButton(
                                onPressed: _retry, child: const Text('Retry')),
                          ]),
                        ),
                      Expanded(child: _content(state)),
                    ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
