import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/order/order_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/order/order_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/order/order_state.dart';
import 'orders_page_state.dart';

/// Maps [OrderBloc] results to the order history screen. A refresh keeps the
/// current list on screen instead of replacing it with a spinner.
class OrdersPageCubit extends Cubit<OrdersPageState> {
  final OrderBloc orderBloc;
  late final StreamSubscription _subscription;

  OrdersPageCubit({required this.orderBloc}) : super(OrdersPageInitial()) {
    _subscription = orderBloc.stream.listen(_onOrderBlocState);
    orderBloc.add(const GetUserOrdersEvent());
  }

  void _onOrderBlocState(OrderState state) {
    if (state is OrderLoadingState) {
      if (this.state is! OrdersPageLoaded) emit(OrdersPageLoading());
    } else if (state is OrdersLoadedState) {
      emit(state.orders.isEmpty
          ? OrdersPageEmpty()
          : OrdersPageLoaded(state.orders));
    } else if (state is OrderErrorState) {
      emit(OrdersPageError(state.message));
    }
  }

  void retryLoad() {
    orderBloc.add(const GetUserOrdersEvent());
  }

  /// Completes when the next load finishes, for pull-to-refresh.
  Future<void> refresh() {
    final done = orderBloc.stream
        .firstWhere((s) => s is OrdersLoadedState || s is OrderErrorState);
    retryLoad();
    return done.then((_) {}, onError: (_) {});
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
