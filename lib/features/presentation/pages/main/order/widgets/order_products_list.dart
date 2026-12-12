import 'package:flutter/material.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_product_item.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_section.dart';

/// Items saved on the order, with review access once delivered.
class OrderProductsList extends StatelessWidget {
  final OrderEntities order;

  const OrderProductsList({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final count = order.items.length;
    return OrderSection(
      title: count == 1 ? '1 product' : '$count products',
      child: Column(
        children: [
          for (final item in order.items)
            OrderProductItem(item: item, orderStatus: order.status),
        ],
      ),
    );
  }
}
