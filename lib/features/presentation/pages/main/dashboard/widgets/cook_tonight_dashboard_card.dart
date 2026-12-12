import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';

class CookTonightDashboardCard extends StatelessWidget {
  const CookTonightDashboardCard({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
        margin: EdgeInsets.zero,
        color: scheme.secondaryContainer,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24), side: BorderSide.none),
        child: InkWell(
          onTap: () => AppNavigation.openTab(context, NavigationCubit.ai),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                    color: scheme.primary, shape: BoxShape.circle),
                child: Icon(Icons.auto_awesome, color: scheme.onPrimary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cook Tonight with Rizq AI',
                          style: theme.textTheme.titleMedium?.copyWith(
                              color: scheme.onSecondaryContainer,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(
                          'Turn a dish into an ingredient list. Review your choices before adding to cart.',
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: scheme.onSecondaryContainer)),
                      const SizedBox(height: 8),
                      TextButton.icon(
                          style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              foregroundColor: scheme.onSecondaryContainer),
                          onPressed: () => AppNavigation.openTab(
                              context, NavigationCubit.ai),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Get Started')),
                    ]),
              ),
            ]),
          ),
        ));
  }
}
