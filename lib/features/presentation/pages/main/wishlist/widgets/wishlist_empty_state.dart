import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_colors.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/widgets/extensions/sized_box.dart';

// ---------------- Controllers & Classes ----------------

/// Displays a friendly placeholder view when the user has no saved items in their favorites.
class WishlistEmptyState extends StatelessWidget {
  const WishlistEmptyState({super.key});

  // ---------------- Build Method ----------------

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.favorite_border,
            size: 80,
            color: AppColors.grey400,
          ),
          16.h,
          Text(
            'No Favorites Yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          8.h,
          Text(
            'Add products to your favorites to see them here',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.grey600,
                ),
            textAlign: TextAlign.center,
          ),
          24.h,
          ElevatedButton(
            onPressed: () {
              AppNavigation.openTab(context, NavigationCubit.home);
            },
            child: const Text('Continue Shopping'),
          ),
        ],
      ),
    );
  }
}
