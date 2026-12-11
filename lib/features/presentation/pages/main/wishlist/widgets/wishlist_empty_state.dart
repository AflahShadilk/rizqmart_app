import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';

class WishlistEmptyState extends StatelessWidget {
  const WishlistEmptyState({super.key});

  @override
  Widget build(BuildContext context) => AppStateView(
        icon: Icons.favorite_border,
        title: 'Your wishlist is empty',
        message: 'Tap the heart on any product to save it here.',
        actionLabel: 'Continue shopping',
        onAction: () => AppNavigation.openTab(context, NavigationCubit.home),
      );
}
