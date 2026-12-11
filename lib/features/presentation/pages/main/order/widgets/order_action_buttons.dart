import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';
import 'package:rizqmart/features/presentation/cubits/order/invoice/invoice_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/order/invoice/invoice_state.dart';
import 'package:rizqmart/features/presentation/cubits/order/order%20cancel/order_cancel_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/order/order%20cancel/order_cancel_state.dart';
import 'package:rizqmart/features/presentation/cubits/order/support/support_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/reusable_main_button.dart';

/// Actions available for an order in its current state.
class OrderActionButtons extends StatelessWidget {
  final OrderEntities order;

  const OrderActionButtons({super.key, required this.order});

  void _openChat(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.chat, arguments: {
      'orderId': order.orderId,
      'orderDisplayId': shortOrderId(order.orderId),
      'deliveryPartnerName': 'RizqMart Support',
      'orderStatus': order.status,
    });
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final refund = refundsToWallet(order);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this order?'),
        content: Text(refund
            ? '${rupees(order.totalCost)} will be refunded to your Rizq wallet. This cannot be undone.'
            : 'This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep order'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: context.cs.error),
            child: const Text('Cancel order'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<OrderCancelCubit>().confirmCancel(order.orderId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = OrderProgress.of(order.status);
    final paymentFailed = order.paymentStatus?.toLowerCase() == 'failed';
    final isStripe = order.paymentMethod.toLowerCase() == 'stripe';
    final cancelling =
        context.watch<OrderCancelCubit>().state is OrderCancelInProgress;
    final invoiceLoading =
        context.watch<InvoiceCubit>().state is InvoiceLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isStripe && paymentFailed) ...[
          MainButton(
            label: 'Retry payment',
            icon: Icons.payment_rounded,
            onPress: () => Navigator.pushNamed(
                context, AppRoutes.paymentProcessing,
                arguments: {
                  'order': order,
                  'paymentMethod': 'stripe',
                  'savedCard': null,
                }),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        OutlinedButton.icon(
          onPressed: invoiceLoading
              ? null
              : () => context.read<InvoiceCubit>().generateAndPrint(order),
          icon: const Icon(Icons.receipt_long_outlined),
          label: Text(invoiceLoading ? 'Preparing invoice...' : 'Invoice'),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: () => _openChat(context),
          icon: const Icon(Icons.chat_bubble_outline),
          label: Text(
              progress.chatClosed ? 'View support chat' : 'Chat with support'),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton.icon(
          onPressed: () =>
              context.read<SupportCubit>().launchSupportEmail(order.orderId),
          icon: const Icon(Icons.mail_outline),
          label: const Text('Email support'),
        ),
        if (progress.canCancel) ...[
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: cancelling ? null : () => _confirmCancel(context),
            style: TextButton.styleFrom(foregroundColor: context.cs.error),
            child: Text(cancelling ? 'Cancelling...' : 'Cancel order'),
          ),
        ],
      ],
    );
  }
}
