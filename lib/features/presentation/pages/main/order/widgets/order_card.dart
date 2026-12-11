import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_status_chip.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';

/// Summary row of one order in the order history.
class OrderCard extends StatelessWidget {
  final OrderEntities order;

  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final date =
        DateFormat('d MMM yyyy, h:mm a').format(order.createdAt.toLocal());
    final units = order.items.fold<int>(0, (sum, item) => sum + item.count);
    final names = order.items.map((item) => item.name).join(', ');
    final muted =
        context.ts.bodySmall?.copyWith(color: context.cs.onSurfaceVariant);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, AppRoutes.orderDetails,
            arguments: order),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order #${shortOrderId(order.orderId)}',
                          style: context.ts.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: AppSpacing.xs),
                      Text(date, style: muted),
                    ],
                  ),
                  OrderStatusChip(status: order.status),
                ],
              ),
              if (names.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(names,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.ts.bodyMedium),
              ],
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(units == 1 ? '1 item' : '$units items', style: muted),
                  Text(paymentMethodLabel(order.paymentMethod), style: muted),
                  Text(rupees(order.totalCost),
                      style: context.ts.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: context.cs.primary)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
