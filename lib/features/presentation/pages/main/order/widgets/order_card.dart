import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_status_chip.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';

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
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: BorderSide(color: context.cs.outlineVariant)),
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
              if (order.items.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                _Thumbnails(order: order),
              ],
              if (names.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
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
              const Divider(height: AppSpacing.xl),
              Row(children: [
                Expanded(
                  child: Text('View details',
                      style: context.ts.labelLarge?.copyWith(
                          color: context.cs.primary,
                          fontWeight: FontWeight.w700)),
                ),
                Icon(Icons.chevron_right_rounded, color: context.cs.primary),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// First three product photos of the order, then "+N" for the rest.
class _Thumbnails extends StatelessWidget {
  final OrderEntities order;
  const _Thumbnails({required this.order});

  static const double size = 48;

  @override
  Widget build(BuildContext context) {
    final items = order.items;
    final extra = items.length - 3;
    return ExcludeSemantics(
      child: Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: [
        for (final item in items.take(3))
          ProductImage(
              imageUrl: VariantValues.of(item, item.variantIndex).image,
              fallbackName: item.name,
              height: size,
              width: size),
        if (extra > 0)
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: context.cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12)),
            child: Text('+$extra',
                style: context.ts.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ),
      ]),
    );
  }
}
