import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';

class OfferBannerWidget extends StatelessWidget {
  const OfferBannerWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
        color: theme.colorScheme.primaryContainer,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.shopping_basket_outlined,
                color: theme.colorScheme.onPrimaryContainer, size: 32),
            const SizedBox(height: 12),
            Text('Your everyday shop',
                style: theme.textTheme.headlineSmall
                    ?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
            const SizedBox(height: 8),
            Text('Groceries and essentials, all in one place.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onPrimaryContainer)),
            const SizedBox(height: 12),
            FilledButton.tonal(
                onPressed: () =>
                    AppNavigation.openTab(context, NavigationCubit.explore),
                child: const Text('Explore products')),
          ]),
        ));
  }
}
