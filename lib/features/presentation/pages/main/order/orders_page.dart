import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';
import 'package:rizqmart/features/presentation/bloc/main/order/order_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/order/orders/orders_page_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/order/orders/orders_page_state.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_card.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';

/// Order history split into active, completed and cancelled orders.
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          OrdersPageCubit(orderBloc: context.read<OrderBloc>()),
      child: const _OrdersView(),
    );
  }
}

class _OrdersView extends StatelessWidget {
  const _OrdersView();

  static const _tabs = [
    (OrderGroup.active, 'Active'),
    (OrderGroup.completed, 'Completed'),
    (OrderGroup.cancelled, 'Cancelled'),
  ];

  void _leave(BuildContext context, bool canPop) {
    if (canPop) {
      Navigator.pop(context);
    } else {
      AppNavigation.openTab(context, NavigationCubit.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);
    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) AppNavigation.openTab(context, NavigationCubit.home);
      },
      child: BlocBuilder<OrdersPageCubit, OrdersPageState>(
        builder: (context, state) {
          final loaded = state is OrdersPageLoaded ? state : null;
          return DefaultTabController(
            length: _tabs.length,
            child: Scaffold(
              appBar: AppBar(
                leading: BackButton(onPressed: () => _leave(context, canPop)),
                title: const Text('My orders'),
                bottom: loaded == null
                    ? null
                    : TabBar(
                        tabs: [
                          for (final (group, label) in _tabs)
                            Tab(
                                text:
                                    '$label (${loaded.inGroup(group).length})'),
                        ],
                      ),
              ),
              body: switch (state) {
                OrdersPageLoaded() => TabBarView(
                    children: [
                      for (final (group, label) in _tabs)
                        _OrderList(state: state, group: group, label: label),
                    ],
                  ),
                OrdersPageError(:final message) => AppStateView(
                    icon: Icons.cloud_off_outlined,
                    title: 'Could not load your orders',
                    message: message,
                    actionLabel: 'Retry',
                    onAction: context.read<OrdersPageCubit>().retryLoad,
                    isError: true,
                  ),
                OrdersPageEmpty() => AppStateView(
                    icon: Icons.receipt_long_outlined,
                    title: 'No orders yet',
                    message: 'Orders you place will appear here.',
                    actionLabel: 'Start shopping',
                    onAction: () =>
                        AppNavigation.openTab(context, NavigationCubit.home),
                  ),
                _ => const Center(child: CircularProgressIndicator()),
              },
            ),
          );
        },
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  final OrdersPageLoaded state;
  final OrderGroup group;
  final String label;

  const _OrderList(
      {required this.state, required this.group, required this.label});

  @override
  Widget build(BuildContext context) {
    final orders = state.inGroup(group);
    final cubit = context.read<OrdersPageCubit>();
    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: orders.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: context.pagePadding,
              children: [
                const SizedBox(height: AppSpacing.xxl),
                Icon(Icons.inbox_outlined,
                    size: AppSpacing.touchTarget,
                    color: context.cs.onSurfaceVariant),
                const SizedBox(height: AppSpacing.md),
                Text('No ${label.toLowerCase()} orders',
                    textAlign: TextAlign.center, style: context.ts.titleMedium),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: context.pagePadding,
              itemCount: orders.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, index) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                      maxWidth: AppSpacing.contentMaxWidth),
                  child: OrderCard(order: orders[index]),
                ),
              ),
            ),
    );
  }
}
