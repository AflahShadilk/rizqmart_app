/// Progress of cancelling one order from its details page.
abstract class OrderCancelState {}

class OrderCancelInitial extends OrderCancelState {}

class OrderCancelInProgress extends OrderCancelState {}

class OrderCancelSuccess extends OrderCancelState {}

class OrderCancelFailure extends OrderCancelState {
  final String message;
  OrderCancelFailure(this.message);
}
