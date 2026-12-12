import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_state.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_event.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/dashboard/search/dash_board_search_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/search_bar/search_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/search_bar/search_state.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/offer_banner_widget.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/responsive_wrapper.dart';
import 'topbar_items.dart';
import 'widgets/all_products_section.dart';
import 'widgets/cook_tonight_dashboard_card.dart';
import 'widgets/exclusive_offers_section.dart';
import 'widgets/home_categories.dart';
import 'widgets/product_grid.dart';

class DashboardPage extends StatelessWidget {
  final FirebaseAuth? auth;
  const DashboardPage({super.key, this.auth});
  @override
  Widget build(BuildContext context) => BlocProvider(
      create: (context) =>
          DashboardSearchCubit(searchCubit: context.read<SearchCubit>()),
      child: _DashboardView(auth: auth));
}

class _DashboardView extends StatefulWidget {
  final FirebaseAuth? auth;
  const _DashboardView({this.auth});
  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  List<ProductEntities>? _products;
  Completer<void>? _refreshCompleter;
  late final DashBloc _dashboard;
  late final WishListBloc _wishlist;
  late final NotificationBloc _notifications;
  late final FirebaseAuth _auth;

  @override
  void initState() {
    super.initState();
    _auth = widget.auth ?? FirebaseAuth.instance;
    _dashboard = context.read<DashBloc>();
    _wishlist = context.read<WishListBloc>();
    _notifications = context.read<NotificationBloc>();
    if (_dashboard.state is LoadedProductState) {
      _setCatalog((_dashboard.state as LoadedProductState).products);
    }
    _dashboard.add(const LoadingProductsEvent());
    final user = _auth.currentUser;
    if (user != null) {
      context.read<AddressBloc>().add(LoadAddressesEvent(userId: user.uid));
      _wishlist.add(GetAllWishListEvent());
      _notifications.add(LoadNotificationsEvent(user.uid));
    } else {
      _wishlist.add(ResetWishListEvent());
      _notifications.add(const ResetNotificationsEvent());
    }
  }

  void _setCatalog(List<ProductEntities> products) {
    _products = products;
    context.read<SearchCubit>().setItems(products);
    context.read<DashboardSearchCubit>().search(_searchController.text);
  }

  void _showError(String message) {
    if (context.read<NavigationCubit>().state == NavigationCubit.home &&
        (ModalRoute.of(context)?.isCurrent ?? false)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _refresh() async {
    if (_refreshCompleter != null) return _refreshCompleter!.future;
    final completer = Completer<void>();
    _refreshCompleter = completer;
    _dashboard.add(const LoadingProductsEvent());
    unawaited(context.read<AvailableCouponCubit>().loadCoupons());
    final user = _auth.currentUser;
    if (user != null) _notifications.add(LoadNotificationsEvent(user.uid));
    try {
      await completer.future.timeout(const Duration(seconds: 15));
    } on TimeoutException {
      if (mounted) {
        _showError('Refresh is taking longer than expected. Please try again.');
      }
    } finally {
      if (_refreshCompleter == completer) _refreshCompleter = null;
    }
  }

  @override
  void dispose() {
    if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
      _refreshCompleter!.complete();
    }
    if (!_dashboard.isClosed) _dashboard.add(const ResetDashboardEvent());
    if (!_wishlist.isClosed) _wishlist.add(ResetWishListEvent());
    if (!_notifications.isClosed) {
      _notifications.add(const ResetNotificationsEvent());
    }
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Centres content at 1200 px and applies the page padding, as slivers.
  Widget _constrained(Widget sliver) =>
      SliverLayoutBuilder(builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final padding = AppSpacing.pagePadding(width);
        final side = width > 1200 ? (width - 1200) / 2 : 0.0;
        return SliverPadding(
            padding: padding.copyWith(
                left: side + padding.left, right: side + padding.right),
            sliver: sliver);
      });

  Widget _content(DashState state) {
    if (_products == null) {
      return SliverToBoxAdapter(
          child: state is FailureLoadingProductState
              ? AppStateView(
                  icon: Icons.cloud_off_outlined,
                  title: 'Unable to load groceries',
                  message: 'Please check your connection and try again.',
                  isError: true,
                  actionLabel: 'Retry products',
                  onAction: () => _dashboard.add(const LoadingProductsEvent()))
              : const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(
                      child: CircularProgressIndicator(
                          semanticsLabel: 'Loading groceries'))));
    }
    return BlocBuilder<SearchCubit, SearchState>(builder: (context, search) {
      final searching = _searchController.text.trim().isNotEmpty;
      final products = searching && search is SearchReasultState
          ? search.filteredItems.whereType<ProductEntities>().toList()
          : _products!;
      return SliverMainAxisGroup(slivers: [
        SliverToBoxAdapter(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              if (state is FailureLoadingProductState) ...[
                Text('Unable to refresh. Showing the last loaded products.',
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error)),
                Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                        onPressed: () =>
                            _dashboard.add(const LoadingProductsEvent()),
                        child: const Text('Retry products'))),
              ],
              if (!searching) ...[
                const OfferBannerWidget(),
                const SizedBox(height: 24),
                HomeCategories(products: _products!),
                const SizedBox(height: 24),
                const CookTonightDashboardCard(),
                const SizedBox(height: 24),
                ExclusiveOffersSection(products: _products!),
                const SizedBox(height: 24),
              ],
              if (products.isEmpty)
                AppStateView(
                    icon: Icons.shopping_basket_outlined,
                    title:
                        searching ? 'No matching products' : 'No products yet',
                    message: searching
                        ? 'Try another product, brand or category.'
                        : 'Please check back soon.',
                    actionLabel:
                        searching ? 'Clear search' : 'Refresh products',
                    onAction: () {
                      if (searching) {
                        _searchController.clear();
                        context.read<DashboardSearchCubit>().clearSearch();
                      } else {
                        _dashboard.add(const LoadingProductsEvent());
                      }
                    })
              else
                AllProductsSection(
                    products: products, auth: _auth, isSearching: searching),
            ])),
        if (products.isNotEmpty)
          SliverProductGrid(products: products, auth: _auth),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) => ResponsiveWrapper(
          child: MultiBlocListener(
        listeners: [
          BlocListener<DashBloc, DashState>(listener: (context, state) {
            if (state is LoadedProductState) _setCatalog(state.products);
            if (state is LoadedProductState ||
                state is FailureLoadingProductState) {
              if (_refreshCompleter != null &&
                  !_refreshCompleter!.isCompleted) {
                _refreshCompleter!.complete();
              }
            }
          }),
          BlocListener<CartBloc, CartState>(listener: (context, state) {
            if (state is CartErrorState) _showError(state.message);
          }),
          BlocListener<WishListBloc, WishListState>(listener: (context, state) {
            if (state is FailureWishListState) _showError(state.message);
          }),
        ],
        child: Scaffold(
            body: BlocBuilder<DashBloc, DashState>(
          builder: (context, state) => RefreshIndicator(
              onRefresh: _refresh,
              child: CustomScrollView(
                key: const PageStorageKey('home-scroll'),
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                      child: Center(
                          child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1200),
                              child: TopBarItems(
                                  searchController: _searchController,
                                  auth: _auth,
                                  onSearch: (query) => context
                                      .read<DashboardSearchCubit>()
                                      .search(query))))),
                  // Page padding as slivers so only visible product rows
                  // are built while scrolling.
                  _constrained(_content(state)),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              )),
        )),
      ));
}
