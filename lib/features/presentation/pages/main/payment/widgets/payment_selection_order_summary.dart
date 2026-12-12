import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';

/// Tonal card with the order total at the top of the payment method page.
class PaymentSelectionOrderSummary extends StatelessWidget {
  final double totalCost;

  const PaymentSelectionOrderSummary({super.key, required this.totalCost});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cs.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Amount to pay',
                    style: context.ts.labelLarge
                        ?.copyWith(color: context.cs.onSurfaceVariant)),
                const SizedBox(height: AppSpacing.xs),
                Text(rupees(totalCost),
                    style: context.ts.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: context.cs.onPrimaryContainer)),
              ],
            ),
          ),
          Icon(Icons.verified_user_outlined,
              color: context.cs.onPrimaryContainer),
        ]),
      ),
    );
  }
}
