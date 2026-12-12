import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';

class OfferBannerWidget extends StatelessWidget {
  const OfferBannerWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final background = dark ? scheme.primaryContainer : scheme.primary;
    final foreground = dark ? scheme.onPrimaryContainer : scheme.onPrimary;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: background,
        child: Stack(children: [
          // Large faint basket as a background mark; purely decorative.
          Positioned(
            right: -24,
            bottom: -28,
            child: ExcludeSemantics(
              child: Icon(Icons.shopping_basket_rounded,
                  size: 168, color: foreground.withValues(alpha: 0.10)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your everyday shop',
                  style: theme.textTheme.headlineSmall?.copyWith(
                      color: foreground, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('Groceries and essentials, all in one place.',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: foreground.withValues(alpha: 0.85))),
              const SizedBox(height: 16),
              FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: foreground,
                      foregroundColor: background,
                      shape: const StadiumBorder()),
                  onPressed: () =>
                      AppNavigation.openTab(context, NavigationCubit.explore),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('Explore products')),
            ]),
          ),
        ]),
      ),
    );
  }
}
