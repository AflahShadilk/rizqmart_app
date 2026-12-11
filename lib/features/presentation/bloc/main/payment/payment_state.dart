import 'package:equatable/equatable.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/entities/main/payment_entity.dart';

/// Base abstract class encapsulating possible UI states during the payment timeline.
abstract class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object?> get props => [];
}

class PaymentInitialState extends PaymentState {
  const PaymentInitialState();
}

class PaymentLoadingState extends PaymentState {
  final String message;
  const PaymentLoadingState(this.message);

  @override
  List<Object?> get props => [message];
}

class PaymentMethodSelectedState extends PaymentState {
  final String paymentMethod;
  final OrderEntities order;

  const PaymentMethodSelectedState({
    required this.paymentMethod,
    required this.order,
  });

  @override
  List<Object?> get props => [paymentMethod, order];
}

class PaymentSuccessState extends PaymentState {
  final String orderId;
  final PaymentEntity? payment;
  final OrderEntities order;

  const PaymentSuccessState({
    required this.orderId,
    required this.payment,
    required this.order,
  });

  @override
  List<Object?> get props => [orderId, payment, order];
}

class PaymentFailedState extends PaymentState {
  final String message;

  /// True when money was taken but the order was not saved; retrying would
  /// charge again.
  final bool paymentTaken;
  const PaymentFailedState(this.message, {this.paymentTaken = false});

  @override
  List<Object?> get props => [message, paymentTaken];
}

class CancellationSuccessState extends PaymentState {
  final String orderId;
  final PaymentEntity cancelledPayment;
  final double refundAmount;

  const CancellationSuccessState({
    required this.orderId,
    required this.cancelledPayment,
    required this.refundAmount,
  });

  @override
  List<Object?> get props => [orderId, cancelledPayment, refundAmount];
}

class RefundSuccessState extends PaymentState {
  final String message;
  const RefundSuccessState(this.message);

  @override
  List<Object?> get props => [message];
}
