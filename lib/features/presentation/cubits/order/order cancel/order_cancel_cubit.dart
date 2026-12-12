import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/order/order_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/order/order_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/order/order_state.dart';
import 'order_cancel_state.dart';

/// Sends a cancellation to [OrderBloc] and waits for the result for that
/// order before reporting success or failure.
class OrderCancelCubit extends Cubit<OrderCancelState> {
  final OrderBloc orderBloc;
  StreamSubscription<OrderState>? _subscription;

  OrderCancelCubit({required this.orderBloc}) : super(OrderCancelInitial());

  void confirmCancel(String orderId) {
    if (state is OrderCancelInProgress) return;
    emit(OrderCancelInProgress());
    _subscription?.cancel();
    _subscription = orderBloc.stream.listen((result) {
      if (result is OrderCancelledState && result.orderId == orderId) {
        _finish(OrderCancelSuccess());
      } else if (result is OrderCancelFailedState &&
          result.orderId == orderId) {
        _finish(OrderCancelFailure(result.message));
      }
    });
    orderBloc.add(CancelOrderEvent(orderId));
  }

  void _finish(OrderCancelState result) {
    _subscription?.cancel();
    _subscription = null;
    emit(result);
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
