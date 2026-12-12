import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/wallet_transaction_entity.dart';
import 'package:rizqmart/features/presentation/pages/main/wallet/widgets/wallet_transaction_item.dart';

/// Wallet transactions grouped by month, newest first as loaded, or an
/// empty message when there are none.
class WalletTransactionList extends StatelessWidget {
  final List<WalletTransactionEntity> transactions;

  const WalletTransactionList({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<WalletTransactionEntity>>{};
    final month = DateFormat('MMMM yyyy');
    for (final transaction in transactions) {
      groups
          .putIfAbsent(month.format(transaction.timestamp), () => [])
          .add(transaction);
    }
    final muted = context.cs.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('Transaction History',
              style: context.ts.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: AppSpacing.md),
        if (transactions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Column(children: [
              Icon(Icons.receipt_long_outlined, size: 40, color: muted),
              const SizedBox(height: AppSpacing.sm),
              Text('No transactions yet',
                  style: context.ts.bodyMedium?.copyWith(color: muted)),
            ]),
          )
        else
          for (final entry in groups.entries) ...[
            Padding(
              padding: const EdgeInsets.only(
                  top: AppSpacing.sm, bottom: AppSpacing.sm),
              child: Text(entry.key,
                  style: context.ts.labelLarge?.copyWith(color: muted)),
            ),
            for (final transaction in entry.value)
              WalletTransactionItem(transaction: transaction),
          ],
      ],
    );
  }
}
