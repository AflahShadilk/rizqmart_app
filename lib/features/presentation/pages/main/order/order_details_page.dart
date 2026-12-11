import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';
import 'package:rizqmart/features/presentation/bloc/main/order/order_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/order/order_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/order/order_state.dart';
import 'package:rizqmart/features/presentation/cubits/order/invoice/invoice_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/order/invoice/invoice_state.dart';
import 'package:rizqmart/features/presentation/cubits/order/order%20cancel/order_cancel_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/order/order%20cancel/order_cancel_state.dart';
import 'package:rizqmart/features/presentation/cubits/order/support/support_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/order/support/support_state.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_action_buttons.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_delivery_section.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_header.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_products_list.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_summary_section.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_tracking_stepper.dart';

/// Status, delivery progress, items, bill and actions for one order.
class OrderDetailsPage extends StatelessWidget {
  final OrderEntities order;

  const OrderDetailsPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => InvoiceCubit()),
        BlocProvider(create: (_) => SupportCubit()),
        BlocProvider(
            create: (ctx) =>
                OrderCancelCubit(orderBloc: ctx.read<OrderBloc>())),
      ],
      child: _OrderDetailsView(order: order),
    );
  }
}

class _OrderDetailsView extends StatefulWidget {
  final OrderEntities order;

  const _OrderDetailsView({required this.order});

  @override
  State<_OrderDetailsView> createState() => _OrderDetailsViewState();
}

class _OrderDetailsViewState extends State<_OrderDetailsView> {
  late OrderEntities _order = widget.order;

  void _message(String text, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text),
      backgroundColor: error ? context.cs.error : null,
    ));
  }

  Future<void> _refresh() async {
    final bloc = context.read<OrderBloc>();
    final done = bloc.stream
        .firstWhere((s) => s is OrdersLoadedState || s is OrderErrorState);
    bloc.add(const GetUserOrdersEvent());
    await done.then((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<OrderBloc, OrderState>(
          listener: (context, state) {
            if (state is! OrdersLoadedState) return;
            final updated = state.orders
                .where((o) => o.orderId == _order.orderId)
                .firstOrNull;
            if (updated != null) setState(() => _order = updated);
          },
        ),
        BlocListener<OrderCancelCubit, OrderCancelState>(
          listener: (context, state) {
            if (state is OrderCancelSuccess) {
              _message(refundsToWallet(_order)
                  ? 'Order cancelled. The refund was added to your Rizq wallet.'
                  : 'Order cancelled.');
              setState(() => _order = _order.copyWith(status: 'cancelled'));
            } else if (state is OrderCancelFailure) {
              _message(state.message, error: true);
            }
          },
        ),
        BlocListener<InvoiceCubit, InvoiceState>(
          listener: (context, state) {
            if (state is InvoiceFailure) {
              _message('Could not prepare the invoice. Please try again.',
                  error: true);
            }
          },
        ),
        BlocListener<SupportCubit, SupportState>(
          listener: (context, state) {
            if (state is SupportLaunchFailure) {
              _message('No email app is available on this device.',
                  error: true);
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: const Text('Order details')),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: context.pagePadding,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                      maxWidth: AppSpacing.contentMaxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OrderHeader(order: _order),
                      const SizedBox(height: AppSpacing.md),
                      OrderTrackingStepper(order: _order),
                      const SizedBox(height: AppSpacing.md),
                      OrderDeliverySection(order: _order),
                      const SizedBox(height: AppSpacing.md),
                      OrderProductsList(order: _order),
                      const SizedBox(height: AppSpacing.md),
                      OrderSummarySection(order: _order),
                      const SizedBox(height: AppSpacing.xl),
                      OrderActionButtons(order: _order),
                      const SizedBox(height: AppSpacing.xl),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
