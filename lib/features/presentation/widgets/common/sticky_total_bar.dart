import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';

/// Bottom bar with an amount on the left and the main action on the right,
/// one soft top shadow and safe-area padding. Stacks for large text on
/// narrow phones.
class StickyTotalBar extends StatelessWidget {
  final String label;
  final double amount;

  /// Short line under the amount: savings, or why the action is off.
  final String? note;
  final Color? noteColor;
  final Widget action;
  final VoidCallback? onPressed;
  final double actionMinWidth;

  const StickyTotalBar({
    super.key,
    required this.label,
    required this.amount,
    required this.action,
    required this.onPressed,
    this.note,
    this.noteColor,
    this.actionMinWidth = 160,
  });

  @override
  Widget build(BuildContext context) {
    final info = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: context.ts.labelMedium
                ?.copyWith(color: context.cs.onSurfaceVariant)),
        Text(rupees(amount),
            style:
                context.ts.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        if (note != null)
          Text(note!, style: context.ts.bodySmall?.copyWith(color: noteColor)),
      ],
    );
    final button = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
          minimumSize: Size(actionMinWidth, 52), shape: const StadiumBorder()),
      child: action,
    );

    return DecoratedBox(
      decoration: BoxDecoration(color: context.cs.surface, boxShadow: [
        BoxShadow(
            color: context.cs.shadow.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4)),
      ]),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: LayoutBuilder(builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            if (constraints.maxWidth / scale < 300) {
              return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    info,
                    const SizedBox(height: AppSpacing.sm),
                    button
                  ]);
            }
            return Row(children: [
              Expanded(child: info),
              const SizedBox(width: AppSpacing.md),
              button,
            ]);
          }),
        ),
      ),
    );
  }
}
