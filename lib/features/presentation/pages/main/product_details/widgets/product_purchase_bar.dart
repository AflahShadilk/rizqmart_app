import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/color_getter.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';

/// Sticky quantity and Add to cart bar. Success is reported only after the
/// shared cart confirms the change.
class ProductPurchaseBar extends StatefulWidget {
  final ShowProductEntities product;
  final String productId;
  final int variantIndex;
  final FirebaseAuth? auth;

  /// Existing per-item cart limit; stock can lower it further.
  static const int cartLimit = 20;

  const ProductPurchaseBar({
    super.key,
    required this.product,
    required this.productId,
    required this.variantIndex,
    this.auth,
  });

  @override
  State<ProductPurchaseBar> createState() => _ProductPurchaseBarState();
}

class _ProductPurchaseBarState extends State<ProductPurchaseBar> {
  int _quantity = 1;
  int? _pendingCount;

  @override
  void didUpdateWidget(ProductPurchaseBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.variantIndex != widget.variantIndex) _quantity = 1;
  }

  CartEntities? _inCart(CartState state) => state is CartLoadedState
      ? state.items
          .where((item) =>
              item.id == widget.productId &&
              item.variantIndex == widget.variantIndex)
          .firstOrNull
      : null;

  void _add(CartState cart, int alreadyInCart) {
    if ((widget.auth ?? FirebaseAuth.instance).currentUser == null) {
      AppNavigation.showSignIn(context);
      return;
    }
    final existing = _inCart(cart);
    setState(() => _pendingCount = _quantity);
    final bloc = context.read<CartBloc>();
    if (existing == null) {
      bloc.add(AddToCartEvent(
          productId: widget.productId,
          item: CartEntities(
              id: widget.productId,
              name: widget.product.name,
              brand: widget.product.brand,
              description: widget.product.description,
              variantDetails: widget.product.variantDetails,
              count: _quantity,
              variantIndex: widget.variantIndex,
              userId: '',
              discount: widget.product.discount)));
    } else {
      bloc.add(UpdateQuantityEvent(
          cartItemId: '${widget.productId}_variant_${widget.variantIndex}',
          count: alreadyInCart + _quantity));
    }
  }

  void _report(String message, {bool viewCart = false}) {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(message),
          action: viewCart
              ? SnackBarAction(
                  label: 'View cart',
                  onPressed: () =>
                      AppNavigation.openTab(context, NavigationCubit.cart))
              : null));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final values = VariantValues.of(widget.product, widget.variantIndex);
    return BlocConsumer<CartBloc, CartState>(
      listener: (context, state) {
        final pending = _pendingCount;
        if (pending == null) return;
        if (state is CartErrorState) {
          setState(() => _pendingCount = null);
          _report(state.message);
        } else if (state is CartLoadedState) {
          setState(() {
            _pendingCount = null;
            _quantity = 1;
          });
          _report('Added $pending to cart', viewCart: true);
        }
      },
      builder: (context, cart) {
        final alreadyInCart = _inCart(cart)?.count ?? 0;
        final stock = values.stock;
        final limit = stock == null
            ? 0
            : (stock < ProductPurchaseBar.cartLimit
                ? stock
                : ProductPurchaseBar.cartLimit);
        final remaining = limit - alreadyInCart;
        final price = values.price;
        final canBuy = price != null && remaining > 0;
        final quantity =
            canBuy && _quantity > remaining ? remaining : _quantity;
        final pending = _pendingCount != null;
        final String label;
        if (pending) {
          label = 'Adding…';
        } else if (price == null || stock == null) {
          label = 'Unavailable';
        } else if (stock == 0) {
          label = 'Out of stock';
        } else if (remaining <= 0) {
          label = 'Limit reached in cart';
        } else {
          label = 'Add · ₹${(price * quantity).toStringAsFixed(2)}';
        }
        final stepper = Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(
              tooltip: 'Decrease quantity',
              onPressed: canBuy && !pending && quantity > 1
                  ? () => setState(() => _quantity = quantity - 1)
                  : null,
              icon: const Icon(Icons.remove),
            ),
            Semantics(
              label: 'Quantity $quantity',
              excludeSemantics: true,
              child: SizedBox(
                width: 28,
                child: Text('$quantity',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ),
            ),
            IconButton(
              tooltip: 'Increase quantity',
              onPressed: canBuy && !pending && quantity < remaining
                  ? () => setState(() => _quantity = quantity + 1)
                  : null,
              icon: const Icon(Icons.add),
            ),
          ]),
        );
        final addButton = SizedBox(
          height: 56,
          child: FilledButton(
            style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28)),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              textStyle: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            onPressed: canBuy && !pending
                ? () {
                    _quantity = quantity;
                    _add(cart, alreadyInCart);
                  }
                : null,
            child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    child: pending
                        ? const SizedBox(
                            key: ValueKey('pending'),
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.shopping_bag_outlined,
                            key: ValueKey('bag'), size: 22),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                      child: Text(label,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis)),
                ]),
          ),
        );
        final largeText = MediaQuery.textScalerOf(context).scale(14) > 21;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
                top: BorderSide(color: theme.colorScheme.outlineVariant)),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.shadow.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (alreadyInCart > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(children: [
                      Icon(Icons.check_circle_rounded,
                          size: 18, color: theme.colorScheme.success),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text('$alreadyInCart already in your cart',
                            style: theme.textTheme.bodySmall),
                      ),
                      TextButton(
                        onPressed: () => AppNavigation.openTab(
                            context, NavigationCubit.cart),
                        child: const Text('View cart'),
                      ),
                    ]),
                  ),
                LayoutBuilder(
                  builder: (context, constraints) =>
                      largeText || constraints.maxWidth < 320
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                  Center(child: stepper),
                                  const SizedBox(height: AppSpacing.sm),
                                  addButton,
                                ])
                          : Row(children: [
                              stepper,
                              const SizedBox(width: AppSpacing.md),
                              Expanded(child: addButton),
                            ]),
                ),
              ]),
            ),
          ),
        );
      },
    );
  }
}
