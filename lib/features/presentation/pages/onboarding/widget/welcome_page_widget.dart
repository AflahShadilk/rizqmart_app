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
    final scheme = theme.colorScheme;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 300),
        child: AspectRatio(
          aspectRatio: 1.1,
          child: ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        scheme.primaryContainer,
                        scheme.secondaryContainer,
                      ]),
                  borderRadius: BorderRadius.circular(32)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Stack(alignment: Alignment.center, children: [
                  Positioned(
                      top: -40,
                      right: -30,
                      child: _Circle(
                          size: 160,
                          color: scheme.surface.withValues(alpha: 0.25))),
                  Positioned(
                      bottom: -50,
                      left: -40,
                      child: _Circle(
                          size: 180,
                          color: scheme.primary.withValues(alpha: 0.10))),
                  Container(
                    width: 128,
                    height: 128,
                    decoration: BoxDecoration(
                        color: scheme.surface,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: scheme.shadow.withValues(alpha: 0.12),
                              blurRadius: 24,
                              offset: const Offset(0, 8)),
                        ]),
                    child: Icon(icon, size: 64, color: scheme.primary),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 32),
      Text(title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      Text(subtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge
              ?.copyWith(color: scheme.onSurfaceVariant, height: 1.45)),
    ]);
  }
}

class _Circle extends StatelessWidget {
  final double size;
  final Color color;
  const _Circle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}
