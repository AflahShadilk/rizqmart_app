import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';

class CookTonightDashboardCard extends StatelessWidget {
  const CookTonightDashboardCard({super.key});
  @override
  Widget build(BuildContext context) => Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.auto_awesome_outlined),
          const SizedBox(height: 8),
          Text('Cook Tonight with Rizq AI',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text(
              'Turn a dish into an ingredient list. Review your choices before adding to cart.'),
          const SizedBox(height: 8),
          TextButton.icon(
              onPressed: () =>
                  AppNavigation.openTab(context, NavigationCubit.ai),
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Get Started')),
        ]),
      ));
}
