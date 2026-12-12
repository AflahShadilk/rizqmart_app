import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';

/// Titled card used by the settings, help and about pages.
class InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const InfoCard({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xs, AppSpacing.lg, AppSpacing.xs, AppSpacing.sm),
          child: Semantics(
            header: true,
            child: Text(title,
                style: context.ts.labelLarge?.copyWith(
                    color: context.cs.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4)),
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}

/// Scrollable, width-limited body shared by the info pages.
class InfoPageBody extends StatelessWidget {
  final List<Widget> children;

  const InfoPageBody({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: context.pagePadding,
      children: [
        Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.contentMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ],
    );
  }
}
