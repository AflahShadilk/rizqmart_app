import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';

/// Load state of the customer's order history.
abstract class OrdersPageState {}

class OrdersPageInitial extends OrdersPageState {}

class OrdersPageLoading extends OrdersPageState {}

class OrdersPageLoaded extends OrdersPageState {
  final List<OrderEntities> orders;
  OrdersPageLoaded(this.orders);

  List<OrderEntities> inGroup(OrderGroup group) => orders
      .where((order) => OrderProgress.of(order.status).group == group)
      .toList();
}

class OrdersPageEmpty extends OrdersPageState {}

class OrdersPageError extends OrdersPageState {
  final String message;
  OrdersPageError(this.message);
}
