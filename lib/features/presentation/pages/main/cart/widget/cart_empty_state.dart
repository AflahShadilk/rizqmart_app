import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';

/// Shown when the signed-in user's cart has no items.
class CartEmptyView extends StatelessWidget {
  const CartEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppStateView(
      icon: Icons.shopping_cart_outlined,
      title: 'Your cart is empty',
      message: 'Add items to get started.',
      actionLabel: 'Start shopping',
      onAction: () => AppNavigation.openTab(context, NavigationCubit.home),
    );
  }
}
