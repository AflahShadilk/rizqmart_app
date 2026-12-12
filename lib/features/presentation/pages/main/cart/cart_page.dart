import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_state.dart';
import 'package:rizqmart/features/presentation/pages/main/cart/widget/cart_empty_state.dart';
import 'package:rizqmart/features/presentation/pages/main/cart/widget/cart_item_card.dart';
import 'package:rizqmart/features/presentation/pages/main/cart/widget/cart_summary.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/responsive_wrapper.dart';

/// The user's cart with live stock checks and a sticky checkout bar.
class CartPage extends StatefulWidget {
  final FirebaseAuth? auth;
  const CartPage({super.key, this.auth});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  FirebaseAuth get _auth => widget.auth ?? FirebaseAuth.instance;

  /// Rows hidden right away when removed, so a swiped row never comes back
  /// while the cart confirms. Cleared when the removal fails.
  final Set<String> _removing = {};

  @override
  void initState() {
    super.initState();
    if (_auth.currentUser == null) return;
    final cart = context.read<CartBloc>();
    if (cart.state is CartInitialState) cart.add(const GetCartItemsEvent());
    final catalog = context.read<DashBloc>();
    if (catalog.state is! LoadedProductState) {
      catalog.add(const LoadingProductsEvent());
    }
  }

  void _showError(String message) {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _remove(CartLine line) {
    final cart = context.read<CartBloc>();
    setState(() => _removing.add(line.cartItemId));
    cart.add(RemoveFromCartEvent(line.cartItemId));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Removed ${line.item.name}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (mounted) setState(() => _removing.remove(line.cartItemId));
            cart.add(AddToCartEvent(productId: line.item.id, item: line.item));
          },
        ),
      ));
  }

  void _onCartChanged(CartState state) {
    if (state is CartErrorState && _removing.isNotEmpty) {
      setState(_removing.clear);
    } else if (state is CartLoadedState) {
      final present = {
        for (final item in state.items)
          '${item.id}_variant_${item.variantIndex}'
      };
      _removing.removeWhere((id) => !present.contains(id));
    } else if (state is CartEmptyState) {
      _removing.clear();
    }
  }

  Widget _items(List<CartEntities> items) {
    return BlocBuilder<DashBloc, DashState>(builder: (context, catalog) {
      final lines = cartLines(
              items, catalog is LoadedProductState ? catalog.products : null)
          .where((line) => !_removing.contains(line.cartItemId))
          .toList();
      if (lines.isEmpty) return const CartEmptyView();
      final bill = CartBill.of(lines);
      return Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: context.pagePadding,
              // Builds a screen ahead so photos load before they show.
              cacheExtent: 800,
              itemCount: lines.length + 1,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, index) => index == lines.length
                  ? CartBillCard(bill: bill)
                  : CartItemCard(
                      key: ValueKey(lines[index].cartItemId),
                      line: lines[index],
                      onRemove: () => _remove(lines[index])),
            ),
          ),
          CartSummaryBar(
            bill: bill,
            onCheckout: () => Navigator.pushNamed(context, AppRoutes.checkout),
          ),
        ],
      );
    });
  }

  Widget _body(CartState state) {
    if (_auth.currentUser == null) {
      return AppStateView(
          icon: Icons.shopping_cart_outlined,
          title: 'Sign in to see your cart',
          message: 'Items you add are kept with your account.',
          actionLabel: 'Sign in',
          onAction: () => AppNavigation.showSignIn(context));
    }
    if (state is CartLoadedState) return _items(state.items);
    if (state is CartEmptyState) return const CartEmptyView();
    if (state is CartErrorState) {
      return AppStateView(
          icon: Icons.cloud_off_outlined,
          title: 'Unable to load your cart',
          message: 'Please check your connection and try again.',
          isError: true,
          actionLabel: 'Retry',
          onAction: () =>
              context.read<CartBloc>().add(const GetCartItemsEvent()));
    }
    return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading cart'));
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveWrapper(
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<CartBloc, CartState>(
              builder: (context, state) => Text(state is CartLoadedState
                  ? 'My cart (${state.totalItems})'
                  : 'My cart')),
        ),
        body: BlocConsumer<CartBloc, CartState>(
          listener: (context, state) {
            _onCartChanged(state);
            if (state is CartErrorState) _showError(state.message);
          },
          // A failed action re-emits the last items right after the error, so
          // only full loads should change the page.
          buildWhen: (previous, current) =>
              current is! CartErrorState ||
              previous is CartLoadingState ||
              previous is CartInitialState,
          builder: (context, state) => _body(state),
        ),
      ),
    );
  }
}
