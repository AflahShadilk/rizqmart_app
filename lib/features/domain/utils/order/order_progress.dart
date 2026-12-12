import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/utils/product/variant_values.dart';

enum OrderGroup { active, completed, cancelled }

/// Customer-facing reading of the status strings stored on order documents.
/// Unknown statuses stay visible under Active with their raw label rather
/// than being guessed into a tracking step.
class OrderProgress {
  final String status;
  final String label;
  final OrderGroup group;

  /// Index into [steps], or null when the order is not on the delivery path.
  final int? step;

  static const steps = [
    'Order placed',
    'Processing',
    'Shipped',
    'Out for delivery',
    'Delivered',
  ];

  const OrderProgress._(this.status, this.label, this.group, this.step);

  factory OrderProgress.of(String raw) {
    final status = raw.trim().toLowerCase();
    return switch (status) {
      'pending' => OrderProgress._(status, 'Placed', OrderGroup.active, 0),
      'pending_payment' =>
        OrderProgress._(status, 'Awaiting payment', OrderGroup.active, null),
      'confirmed' => OrderProgress._(status, 'Confirmed', OrderGroup.active, 1),
      'processing' ||
      'processed' =>
        OrderProgress._(status, 'Processing', OrderGroup.active, 1),
      'shipped' => OrderProgress._(status, 'Shipped', OrderGroup.active, 2),
      'out_for_delivery' ||
      'out for delivery' =>
        OrderProgress._(status, 'Out for delivery', OrderGroup.active, 3),
      'delivered' =>
        OrderProgress._(status, 'Delivered', OrderGroup.completed, 4),
      'cancelled' ||
      'canceled' =>
        OrderProgress._(status, 'Cancelled', OrderGroup.cancelled, null),
      'refunded' =>
        OrderProgress._(status, 'Refunded', OrderGroup.cancelled, null),
      'failed' => OrderProgress._(status, 'Failed', OrderGroup.cancelled, null),
      _ => OrderProgress._(status, _titleCase(status), OrderGroup.active, null),
    };
  }

  /// Orders can be cancelled until they leave the store, matching the rule
  /// enforced again inside the cancellation transaction.
  static const cancellableStatuses = {
    'pending',
    'confirmed',
    'processing',
    'processed',
  };

  bool get canCancel => cancellableStatuses.contains(status);

  bool get isDelivered => status == 'delivered';

  bool get chatClosed => status == 'cancelled' || status == 'canceled';

  static String _titleCase(String status) {
    final words = status
        .split(RegExp(r'[_\s]+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'Unknown';
    final text = words.join(' ');
    return text[0].toUpperCase() + text.substring(1);
  }
}

const prepaidMethods = {'stripe', 'wallet', 'saved_card'};

/// A prepaid order whose payment completed is refunded to the wallet on
/// cancellation; cash on delivery and unpaid orders have nothing to refund.
bool refundsToWallet(OrderEntities order) =>
    prepaidMethods.contains(order.paymentMethod.toLowerCase()) &&
    order.paymentStatus?.toLowerCase() == 'success';

String paymentMethodLabel(String method) =>
    switch (method.trim().toLowerCase()) {
      'cod' => 'Cash on delivery',
      'wallet' => 'Rizq wallet',
      'stripe' || 'saved_card' => 'Card (Stripe)',
      '' => 'Not selected',
      final other => other,
    };

String? paymentStatusLabel(OrderEntities order) {
  final method = order.paymentMethod.toLowerCase();
  return switch (order.paymentStatus?.toLowerCase()) {
    'success' => 'Paid',
    'failed' => 'Payment failed',
    'refunded' => 'Refunded',
    'pending' when method == 'cod' => 'Pay on delivery',
    'pending' => 'Payment pending',
    _ => null,
  };
}

String shortOrderId(String orderId) {
  final id = orderId.trim();
  if (id.isEmpty) return '—';
  return (id.length > 8 ? id.substring(0, 8) : id).toUpperCase();
}

/// Unit price charged for an order line: the stored purchase price when the
/// order has one, otherwise the variant price recorded on the order.
double? orderUnitPrice(CartEntities item) =>
    item.priceAtPurchase ?? VariantValues.of(item, item.variantIndex).price;
