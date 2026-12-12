import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_section.dart';

/// Delivery address, method and notes saved on the order.
class OrderDeliverySection extends StatelessWidget {
  final OrderEntities order;

  const OrderDeliverySection({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final address = order.deliveryAddress?.trim() ?? '';
    final notes = order.deliveryNotes?.trim() ?? '';
    final method = order.deliveryMethod.trim();
    final muted =
        context.ts.bodyMedium?.copyWith(color: context.cs.onSurfaceVariant);
    return OrderSection(
      title: 'Delivery',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(address.isEmpty ? 'No address saved on this order' : address,
              style: address.isEmpty ? muted : context.ts.bodyMedium),
          if (method.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(method, style: muted),
          ],
          if (notes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text('Notes: $notes', style: muted),
          ],
        ],
      ),
    );
  }
}
