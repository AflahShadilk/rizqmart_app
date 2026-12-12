import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';

/// Titled card used for each block of the order details page.
class OrderSection extends StatelessWidget {
  final String title;
  final Widget child;

  const OrderSection({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: BorderSide(color: context.cs.outlineVariant)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title,
                  style: context.ts.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: AppSpacing.md),
            child,
          ],
        ),
      ),
    );
  }
}
