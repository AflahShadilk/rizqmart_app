import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/reusable_main_button.dart';

/// Confirmation shown after an order is saved.
class SuccessPage extends StatelessWidget {
  final List<CartEntities> items;

  const SuccessPage({super.key, this.items = const []});

  void _viewOrders(BuildContext context) {
    final navigator = Navigator.of(context, rootNavigator: true);
    AppNavigation.openTab(context, NavigationCubit.account);
    navigator.pushNamed(AppRoutes.orders);
  }

  @override
  Widget build(BuildContext context) {
    final units = items.fold<int>(0, (sum, item) => sum + item.count);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) AppNavigation.openTab(context, NavigationCubit.home);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: context.pagePadding,
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.contentMaxWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExcludeSemantics(
                      child: Lottie.asset('assets/lottie/Success.json',
                          height: 200, repeat: false),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text('Order placed',
                          textAlign: TextAlign.center,
                          style: context.ts.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      units == 0
                          ? 'You can follow its status in My orders.'
                          : 'We received your order of '
                              '${units == 1 ? '1 item' : '$units items'}. '
                              'You can follow its status in My orders.',
                      textAlign: TextAlign.center,
                      style: context.ts.bodyLarge
                          ?.copyWith(color: context.cs.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    MainButton(
                        label: 'View my orders',
                        onPress: () => _viewOrders(context)),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () =>
                          AppNavigation.openTab(context, NavigationCubit.home),
                      child: const Text('Continue shopping'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
