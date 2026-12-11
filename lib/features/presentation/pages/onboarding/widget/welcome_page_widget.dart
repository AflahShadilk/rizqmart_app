import 'package:flutter/material.dart';

class OnboardingPageContent extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  const OnboardingPageContent(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(32)),
          child: Icon(icon,
              size: 80, color: theme.colorScheme.onPrimaryContainer)),
      const SizedBox(height: 32),
      Text(title,
          textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
      const SizedBox(height: 16),
      Text(subtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
    ]);
  }
}
