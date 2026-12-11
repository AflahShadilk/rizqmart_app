import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_colors.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';

/// Pill showing the customer-facing label of an order status.
class OrderStatusChip extends StatelessWidget {
  final String status;

  const OrderStatusChip({super.key, required this.status});

  static Color colorFor(BuildContext context, OrderProgress progress) {
    if (progress.group == OrderGroup.cancelled) return context.cs.error;
    if (progress.group == OrderGroup.completed) {
      return context.isDarkMode ? AppColors.successDark : AppColors.success500;
    }
    if (progress.status == 'pending_payment') {
      return context.isDarkMode ? AppColors.warningDark : AppColors.warning500;
    }
    return context.cs.primary;
  }

  @override
  Widget build(BuildContext context) {
    final progress = OrderProgress.of(status);
    final color = colorFor(context, progress);
    return Semantics(
      label: 'Status: ${progress.label}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: Text(
          progress.label,
          style: context.ts.labelMedium
              ?.copyWith(color: color, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
