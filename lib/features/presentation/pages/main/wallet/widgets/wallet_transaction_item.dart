import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/color_getter.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/wallet_transaction_entity.dart';
import 'package:rizqmart/features/presentation/widgets/common/status_chip.dart';

/// One transaction: direction icon, description, date, signed amount (green
/// for money in, red for money out) and a status chip unless completed.
class WalletTransactionItem extends StatelessWidget {
  final WalletTransactionEntity transaction;

  const WalletTransactionItem({super.key, required this.transaction});

  bool get _isCredit =>
      transaction.type == TransactionType.refund ||
      transaction.type == TransactionType.deposit;

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final color = _isCredit ? cs.success : cs.error;
    final status = transaction.status;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: LayoutBuilder(builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            // Large text on a narrow phone: the amount moves under the date.
            final stacked = constraints.maxWidth / scale < 300;
            final amount = Text(
                '${_isCredit ? "+" : "-"} ₹${transaction.amount.toStringAsFixed(2)}',
                style: context.ts.titleSmall
                    ?.copyWith(color: color, fontWeight: FontWeight.w700));
            final chip = status == TransactionStatus.completed
                ? null
                : StatusChip(
                    label: switch (status) {
                      TransactionStatus.pending => 'Pending',
                      TransactionStatus.failed => 'Failed',
                      TransactionStatus.cancelled => 'Cancelled',
                      TransactionStatus.completed => 'Completed',
                    },
                    tone: status == TransactionStatus.pending
                        ? StatusTone.warning
                        : StatusTone.error,
                  );
            return Row(children: [
              CircleAvatar(
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(
                    _isCredit
                        ? Icons.south_west_rounded
                        : Icons.north_east_rounded,
                    color: color,
                    size: 20),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(transaction.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.ts.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(
                        DateFormat('d MMM yyyy, h:mm a')
                            .format(transaction.timestamp),
                        style: context.ts.bodySmall
                            ?.copyWith(color: cs.onSurfaceVariant)),
                    if (stacked) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [amount, if (chip != null) chip]),
                    ],
                  ],
                ),
              ),
              if (!stacked) ...[
                const SizedBox(width: AppSpacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    amount,
                    if (chip != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      chip,
                    ],
                  ],
                ),
              ],
            ]);
          }),
        ),
      ),
    );
  }
}
