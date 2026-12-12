import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_section.dart';

/// Bill saved on the order. The subtotal already includes product offers,
/// so only the coupon is deducted; `discount` holds offers plus coupon and
/// is shown as total savings.
class OrderSummarySection extends StatelessWidget {
  final OrderEntities order;

  const OrderSummarySection({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final coupon = order.discountAmount ?? 0;
    return OrderSection(
      title: 'Bill details',
      child: Column(
        children: [
          _Row('Items', rupees(order.subtotal)),
          _Row('Delivery',
              order.deliveryFee == 0 ? 'Free' : rupees(order.deliveryFee)),
          if (coupon > 0)
            _Row(
                'Coupon${order.couponName == null ? '' : ' (${order.couponName})'}',
                '-${rupees(coupon)}'),
          const Divider(height: AppSpacing.xl),
          _Row('Total', rupees(order.totalCost), bold: true),
          if (order.discount > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('You saved ${rupees(order.discount)} on this order',
                  style: context.ts.bodySmall
                      ?.copyWith(color: context.cs.primary)),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _Row(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = (bold ? context.ts.titleMedium : context.ts.bodyMedium)
        ?.copyWith(fontWeight: bold ? FontWeight.w700 : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: AppSpacing.sm),
          Text(value, style: style),
        ],
      ),
    );
  }
}
