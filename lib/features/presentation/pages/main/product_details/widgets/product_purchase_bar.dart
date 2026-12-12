import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/domain/entities/main/show_product_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/add_to_cart_button.dart';

/// Sticky bottom bar: price on the left, the shared add-to-cart pill on the
/// right. Once the item is in the cart the pill becomes a stepper and the
/// left side shows the cart total for it with a link to the cart.
class ProductPurchaseBar extends StatelessWidget {
  final ShowProductEntities product;
  final String productId;
  final int variantIndex;
  final FirebaseAuth? auth;

  const ProductPurchaseBar({
    super.key,
    required this.product,
    required this.productId,
    required this.variantIndex,
    this.auth,
  });

  void _report(BuildContext context, String message, {bool viewCart = false}) {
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
    final values = VariantValues.of(product, variantIndex);
    final price = values.price;
    final inCart = context.select<CartBloc, int>((bloc) {
      final state = bloc.state;
      if (state is! CartLoadedState) return 0;
      return state.items
              .where((item) =>
                  item.id == productId && item.variantIndex == variantIndex)
              .firstOrNull
              ?.count ??
          0;
    });
    final priceText = price == null
        ? 'Price unavailable'
        : '₹${(price * (inCart > 0 ? inCart : 1)).toStringAsFixed(2)}';
    final summary = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(priceText,
            style: theme.textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700)),
        if (inCart > 0)
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('$inCart in your cart', style: theme.textTheme.bodySmall),
            TextButton(
                onPressed: () =>
                    AppNavigation.openTab(context, NavigationCubit.cart),
                child: const Text('View cart')),
          ])
        else if (values.unit.isNotEmpty)
          Text(values.unit,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
    final control = AddToCartButton(
        widget: product,
        productId: productId,
        variantIndex: variantIndex,
        showQuantity: true,
        large: true,
        expand: true,
        availableQuantity: values.stock,
        enabled: price != null && values.variant != null,
        auth: auth,
        onAdded: () => _report(context, 'Added to cart', viewCart: true),
        onFailed: (message) => _report(context, message));
    return Material(
      elevation: 8,
      shadowColor: Colors.black26,
      color: theme.colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
          child: LayoutBuilder(builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            // Large text on narrow phones stacks the price above the button.
            if (constraints.maxWidth / scale < 300) {
              return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    summary,
                    const SizedBox(height: AppSpacing.sm),
                    control
                  ]);
            }
            return Row(children: [
              Expanded(child: summary),
              const SizedBox(width: AppSpacing.md),
              SizedBox(width: 180, child: control),
            ]);
          }),
        ),
      ),
    );
  }
}
