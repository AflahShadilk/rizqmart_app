import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';

/// Balance hero card: muted "Rizq wallet" label, the large balance and the
/// withdraw action.
class WalletBalanceCard extends StatelessWidget {
  final double balance;

  /// Null disables withdrawing (e.g. a zero balance).
  final VoidCallback? onWithdraw;

  const WalletBalanceCard({
    super.key,
    required this.balance,
    required this.onWithdraw,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primary, Color.lerp(cs.primary, cs.tertiary, 0.35)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: cs.primary.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 8)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.account_balance_wallet_outlined,
                  size: 18, color: cs.onPrimary.withValues(alpha: 0.8)),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text('Rizq wallet · Available balance',
                    style: context.ts.labelLarge
                        ?.copyWith(color: cs.onPrimary.withValues(alpha: 0.8))),
              ),
            ]),
            const SizedBox(height: AppSpacing.sm),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text('₹ ${balance.toStringAsFixed(2)}',
                  style: context.ts.displaySmall?.copyWith(
                      color: cs.onPrimary, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onWithdraw,
                icon: const Icon(Icons.north_east_rounded, size: 18),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: cs.onPrimary,
                  foregroundColor: cs.primary,
                  disabledBackgroundColor: cs.onPrimary.withValues(alpha: 0.4),
                  disabledForegroundColor: cs.primary.withValues(alpha: 0.6),
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                ),
                label: const Text('Withdraw Funds',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
