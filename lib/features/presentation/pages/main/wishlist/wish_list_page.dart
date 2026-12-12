import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/wish_list_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_state.dart';
import 'package:rizqmart/features/presentation/pages/main/wishlist/widgets/wishlist_empty_state.dart';
import 'package:rizqmart/features/presentation/pages/main/wishlist/widgets/wishlist_product_grid.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/product_layout_toggle.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/responsive_wrapper.dart';

class FavoritePage extends StatefulWidget {
  final FirebaseAuth? auth;
  const FavoritePage({super.key, this.auth});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  late final FirebaseAuth _auth = widget.auth ?? FirebaseAuth.instance;
  List<WishListEntities>? _items;

  @override
  void initState() {
    super.initState();
    if (_auth.currentUser == null) return;
    final wishlist = context.read<WishListBloc>();
    _remember(wishlist.state);
    if (wishlist.state is! LoadedWishListState) {
      wishlist.add(GetAllWishListEvent());
    }
    final catalog = context.read<DashBloc>();
    if (catalog.state is! LoadedProductState) {
      catalog.add(const LoadingProductsEvent());
    }
  }

  void _remember(WishListState state) {
    if (state is LoadedWishListState) _items = state.items;
    if (state is InitializeWishListState) _items = state.item;
  }

  void _showError(String message) {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _body(WishListState state) {
    if (_auth.currentUser == null) {
      return AppStateView(
          icon: Icons.favorite_border,
          title: 'Sign in to see your wishlist',
          message: 'Saved products are kept with your account.',
          actionLabel: 'Sign in',
          onAction: () => AppNavigation.showSignIn(context));
    }
    final items = _items;
    if (items == null) {
      if (state is FailureWishListState) {
        return AppStateView(
            icon: Icons.cloud_off_outlined,
            title: 'Unable to load your wishlist',
            message: 'Please check your connection and try again.',
            isError: true,
            actionLabel: 'Retry',
            onAction: () =>
                context.read<WishListBloc>().add(GetAllWishListEvent()));
      }
      return const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading wishlist'));
    }
    if (items.isEmpty) return const WishlistEmptyState();
    return BlocBuilder<DashBloc, DashState>(builder: (context, catalog) {
      if (catalog is LoadedProductState) {
        return WishlistProductGrid(
            items: items, catalog: catalog.products, auth: _auth);
      }
      if (catalog is FailureLoadingProductState) {
        return AppStateView(
            icon: Icons.cloud_off_outlined,
            title: 'Unable to load current prices',
            message: 'Please check your connection and try again.',
            isError: true,
            actionLabel: 'Retry',
            onAction: () =>
                context.read<DashBloc>().add(const LoadingProductsEvent()));
      }
      return const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading products'));
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveWrapper(
      child: MultiBlocListener(
        listeners: [
          BlocListener<WishListBloc, WishListState>(listener: (context, state) {
            if (state is FailureWishListState && _items != null) {
              _showError(state.message);
            }
          }),
          BlocListener<CartBloc, CartState>(listener: (context, state) {
            if (state is CartErrorState) _showError(state.message);
          }),
        ],
        child: BlocConsumer<WishListBloc, WishListState>(
          listener: (context, state) => setState(() => _remember(state)),
          builder: (context, state) => Scaffold(
            appBar: AppBar(
              title: Text(_items == null || _items!.isEmpty
                  ? 'Wishlist'
                  : 'Wishlist (${_items!.length})'),
              actions: [
                if (_items?.isNotEmpty ?? false)
                  const Padding(
                      padding: EdgeInsets.only(right: AppSpacing.md),
                      child: ProductLayoutToggle()),
              ],
            ),
            body: _body(state),
          ),
        ),
      ),
    );
  }
}
