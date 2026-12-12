import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';

/// Outlined card for each checkout step, with a numbered header.
class CheckoutSection extends StatelessWidget {
  final int? step;
  final String title;
  final Widget child;
  final Widget? action;

  const CheckoutSection(
      {super.key,
      this.step,
      required this.title,
      required this.child,
      this.action});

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
            Row(
              children: [
                if (step != null) ...[
                  ExcludeSemantics(
                    child: Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: context.cs.primaryContainer,
                          shape: BoxShape.circle),
                      child: Text('$step',
                          style: context.ts.labelMedium?.copyWith(
                              color: context.cs.onPrimaryContainer,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title,
                        style: context.ts.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                ),
                if (action != null) action!,
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            child,
          ],
        ),
      ),
    );
  }
}
