import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_section.dart';

/// Delivery progress built only from the stored order status. Orders that
/// are off the delivery path show a short explanation instead of steps.
class OrderTrackingStepper extends StatelessWidget {
  final OrderEntities order;

  const OrderTrackingStepper({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final progress = OrderProgress.of(order.status);
    final step = progress.step;
    if (step == null) {
      return OrderSection(
        title: 'Order status',
        child: Text(_offPathMessage(progress),
            style: context.ts.bodyMedium
                ?.copyWith(color: context.cs.onSurfaceVariant)),
      );
    }
    return OrderSection(
      title: 'Delivery progress',
      child: Column(
        children: [
          for (var i = 0; i < OrderProgress.steps.length; i++)
            _StepRow(
              label: OrderProgress.steps[i],
              done: i <= step,
              current: i == step,
              last: i == OrderProgress.steps.length - 1,
            ),
        ],
      ),
    );
  }

  String _offPathMessage(OrderProgress progress) => switch (progress.status) {
        'pending_payment' =>
          'Payment has not been completed for this order yet.',
        'cancelled' || 'canceled' => refundsToWallet(order)
            ? 'This order was cancelled. Paid amounts are refunded to your Rizq wallet.'
            : 'This order was cancelled.',
        'refunded' => 'This order was refunded.',
        'failed' => 'This order could not be completed.',
        _ => 'Current status: ${progress.label}.',
      };
}

class _StepRow extends StatelessWidget {
  final String label;
  final bool done;
  final bool current;
  final bool last;

  const _StepRow(
      {required this.label,
      required this.done,
      required this.current,
      required this.last});

  @override
  Widget build(BuildContext context) {
    final color = done ? context.cs.primary : context.cs.outlineVariant;
    return Semantics(
      label: '$label, ${current ? 'current step' : done ? 'done' : 'pending'}',
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: AppSpacing.xl,
              child: Column(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? color : context.cs.surface,
                      border: Border.all(color: color, width: 2),
                    ),
                    child: done
                        ? Icon(Icons.check,
                            size: 14, color: context.cs.onPrimary)
                        : null,
                  ),
                  if (!last)
                    Expanded(
                      child: Container(
                          width: 2,
                          constraints: const BoxConstraints(minHeight: 16),
                          color: color),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: last ? 0 : AppSpacing.lg),
                child: Text(
                  label,
                  style: context.ts.bodyLarge?.copyWith(
                    fontWeight: current ? FontWeight.w600 : FontWeight.normal,
                    color: done ? null : context.cs.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
