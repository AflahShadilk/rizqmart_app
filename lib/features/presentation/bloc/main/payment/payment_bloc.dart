import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/entities/main/payment_entity.dart';
import 'package:rizqmart/features/domain/entities/main/saved_card_entity.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/cancel_order_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/create_order_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/pay_with_cod_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/pay_with_stripe_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/refund_order_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/pay_with_wallet_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/clear_cart_item_usecase.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rizqmart/features/data/data_source/services/notification_service.dart';
import 'package:rizqmart/features/presentation/bloc/main/payment/payment_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/payment/payment_state.dart';

/// Business logic orchestrating various payment gateways (Stripe, COD, Wallet) and order processing.
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final CreateOrderUsecase createOrderUsecase;
  final PayWithStripeUseCase payWithStripeUseCase;
  final PayWithCODUseCase payWithCODUseCase;
  final CancelPaymentOrderUseCase cancelOrderUseCase;
  final RefundOrderUseCase refundOrderUseCase;
  final PayWithWalletUseCase payWithWalletUseCase;
  final ClearCartItemUsecase clearCartItemUsecase;

  OrderEntities? currentOrder;
  String? selectedPaymentMethod;
  SavedCardEntity? selectedSavedCard;
  bool _processing = false;
  final String Function() _newOrderId;
  final Future<void> Function(String orderId, String userId) _notify;

  PaymentBloc({
    required this.createOrderUsecase,
    required this.payWithStripeUseCase,
    required this.payWithCODUseCase,
    required this.cancelOrderUseCase,
    required this.refundOrderUseCase,
    required this.payWithWalletUseCase,
    required this.clearCartItemUsecase,
    String Function()? newOrderId,
    Future<void> Function(String orderId, String userId)? notify,
  })  : _newOrderId = newOrderId ??
            (() => FirebaseFirestore.instance.collection('orders').doc().id),
        _notify = notify ?? _sendSuccessNotification,
        super(const PaymentInitialState()) {
    on<InitializePaymentEvent>(onInitializePayment);
    on<ProcessPaymentEvent>(onProcessPayment);
    on<CancelPaymentEvent>(onCancelPayment);
    on<RefundPaymentEvent>(onRefundPayment);
  }

  static Future<void> _sendSuccessNotification(
      String orderId, String userId) async {
    try {
      // ---------------- In-App Notification via Firestore ----------------
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .add({
        'title': 'Order Placed',
        'body': 'Your order has been placed successfully!',
        'type': 'order',
        'referenceId': orderId,
        'data': {'orderId': orderId},
        'isRead': false,
        'timestamp': Timestamp.now(),
      });

      // ---------------- System Status Bar Notification ----------------
      await NotificationService().showNotification(
        title: 'Order Placed',
        body: 'Your order has been placed successfully!',
        data: {'orderId': orderId, 'type': 'order'},
      );
    } catch (_) {
      // Ignore notification failures
    }
  }

  Future<void> onInitializePayment(
    InitializePaymentEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(const PaymentLoadingState('Initializing payment...'));

    currentOrder = event.order;
    selectedPaymentMethod = event.paymentMethod;
    selectedSavedCard = event.savedCard;

    emit(PaymentMethodSelectedState(
      paymentMethod: event.paymentMethod,
      order: event.order,
    ));
  }

  Future<void> onProcessPayment(
    ProcessPaymentEvent event,
    Emitter<PaymentState> emit,
  ) async {
    final order = currentOrder;
    if (order == null) {
      emit(const PaymentFailedState('Order not initialized'));
      return;
    }
    // A second tap while a payment is running must not charge twice.
    if (_processing) return;
    _processing = true;
    try {
      final pendingOrder = order.copyWith(orderId: _newOrderId());
      switch (selectedPaymentMethod) {
        case 'cod':
          await _payCod(pendingOrder, emit);
        case 'stripe' || 'saved_card':
          emit(const PaymentLoadingState(
              'Processing Stripe payment securely...'));
          final result = await payWithStripeUseCase.call(pendingOrder,
              savedCard: selectedSavedCard);
          await result.fold(
            (failure) async =>
                emit(PaymentFailedState(_stripeMessage(failure.message))),
            (payment) => _finalizePaid(pendingOrder, payment, emit),
          );
        case 'wallet':
          emit(const PaymentLoadingState('Processing Wallet payment...'));
          final result = await payWithWalletUseCase(
            userId: pendingOrder.userId,
            amount: pendingOrder.totalCost,
            orderId: pendingOrder.orderId,
          );
          await result.fold(
            (failure) async => emit(PaymentFailedState(
                'Wallet payment failed: ${failure.message}')),
            (_) => _finalizePaid(pendingOrder, null, emit),
          );
        default:
          emit(PaymentFailedState(
              'Unknown payment method: $selectedPaymentMethod'));
      }
    } finally {
      _processing = false;
    }
  }

  String _stripeMessage(String message) {
    if (message.contains('PaymentMethod was previously used')) {
      return 'Payment failed. Please select or add a new card.';
    }
    if (message.contains('Payment cancelled') || message.contains('Canceled')) {
      return 'Payment was cancelled by the user.';
    }
    return message;
  }

  Future<void> _payCod(
      OrderEntities pendingOrder, Emitter<PaymentState> emit) async {
    emit(const PaymentLoadingState('Processing COD payment...'));
    final created = await createOrderUsecase.call(pendingOrder);
    await created.fold(
      (failure) async => emit(
          PaymentFailedState('Failed to create COD order: ${failure.message}')),
      (createdOrder) async {
        currentOrder = createdOrder;
        final payment = await payWithCODUseCase.call(createdOrder);
        await payment.fold(
          (failure) async => emit(
              PaymentFailedState('COD payment failed: ${failure.message}')),
          (_) => _complete(createdOrder, null, emit),
        );
      },
    );
  }

  /// Saves an order whose payment already succeeded. If saving fails the
  /// customer has been charged, so retrying must not be offered.
  Future<void> _finalizePaid(OrderEntities pendingOrder, PaymentEntity? payment,
      Emitter<PaymentState> emit) async {
    emit(const PaymentLoadingState('Payment complete. Finalizing order...'));
    final created = await createOrderUsecase
        .call(pendingOrder.copyWith(paymentStatus: 'success'));
    await created.fold(
      (failure) async => emit(PaymentFailedState(
        'Your payment went through but the order could not be saved. '
        'Please do not pay again; contact support with reference '
        '${pendingOrder.orderId}.',
        paymentTaken: true,
      )),
      (createdOrder) => _complete(createdOrder, payment, emit),
    );
  }

  Future<void> _complete(OrderEntities createdOrder, PaymentEntity? payment,
      Emitter<PaymentState> emit) async {
    currentOrder = createdOrder;
    await clearCartItemUsecase.call();
    await _notify(createdOrder.orderId, createdOrder.userId);
    emit(PaymentSuccessState(
      orderId: createdOrder.orderId,
      payment: payment,
      order: createdOrder,
    ));
  }

  Future<void> onCancelPayment(
    CancelPaymentEvent event,
    Emitter<PaymentState> emit,
  ) async {
    if (currentOrder == null) {
      emit(const PaymentFailedState('Order not found'));
      return;
    }

    emit(const PaymentLoadingState('Cancelling order...'));

    final result = await cancelOrderUseCase.call(currentOrder!.orderId);

    result.fold(
      (failure) =>
          emit(PaymentFailedState('Failed to cancel: ${failure.message}')),
      (cancelledPayment) {
        final orderId = currentOrder!.orderId;
        currentOrder = null;
        selectedPaymentMethod = null;

        emit(CancellationSuccessState(
          orderId: orderId,
          cancelledPayment: cancelledPayment,
          refundAmount: cancelledPayment.amount,
        ));
      },
    );
  }

  Future<void> onRefundPayment(
    RefundPaymentEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(const PaymentLoadingState('Processing refund...'));
    // The previous implementation was a placeholder.
    // Usually, we would call refundOrderUseCase.
    final result = await refundOrderUseCase.call(event.orderId, event.amount);

    result.fold(
      (failure) =>
          emit(PaymentFailedState('Refund failed: ${failure.message}')),
      (_) => emit(RefundSuccessState(
        'Refund of ₹${event.amount.toStringAsFixed(2)} processed successfully',
      )),
    );
  }
}
