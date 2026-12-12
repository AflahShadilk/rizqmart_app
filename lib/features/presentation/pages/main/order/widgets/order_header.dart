import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_status_chip.dart';

/// Order number, status, placement time and payment state.
class OrderHeader extends StatelessWidget {
  final OrderEntities order;

  const OrderHeader({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final placed =
        DateFormat('d MMM yyyy, h:mm a').format(order.createdAt.toLocal());
    final paymentStatus = paymentStatusLabel(order);
    final muted =
        context.ts.bodyMedium?.copyWith(color: context.cs.onSurfaceVariant);
    final progress = OrderProgress.of(order.status);
    final color = OrderStatusChip.colorFor(context, progress);
    final icon = switch (progress.group) {
      OrderGroup.cancelled => Icons.cancel_outlined,
      OrderGroup.completed => Icons.check_circle_outline_rounded,
      _ => progress.status == 'pending_payment'
          ? Icons.hourglass_empty_rounded
          : Icons.local_shipping_outlined,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withValues(alpha: 0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SelectableText('Order #${shortOrderId(order.orderId)}',
                          style: context.ts.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      OrderStatusChip(status: order.status),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Placed on $placed', style: muted),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    [
                      paymentMethodLabel(order.paymentMethod),
                      if (paymentStatus != null) paymentStatus,
                    ].join(' · '),
                    style: muted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
