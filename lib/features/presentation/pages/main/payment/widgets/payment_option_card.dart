import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/presentation/cubits/payment/payment_selection_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/payment/payment_selection_state.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_state.dart';

/// A selectable payment method card: icon in a tonal circle, name, a short
/// line (wallet balance for the wallet) and the radio on the right. The
/// wallet cannot be picked while its balance is unknown or too low.
class PaymentOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String description;
  final String value;
  final IconData icon;
  final double totalCost;
  final VoidCallback? onAddMoney;

  const PaymentOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.value,
    required this.icon,
    required this.totalCost,
    this.onAddMoney,
  });

  @override
  Widget build(BuildContext context) {
    if (value == 'wallet') return _walletOption(context);
    return BlocBuilder<PaymentSelectionCubit, PaymentSelectionState>(
      builder: (context, state) => _OptionShell(
        selected: state.selectedPayment == value,
        icon: icon,
        title: title,
        subtitle: subtitle,
        description: description,
        onTap: () => context.read<PaymentSelectionCubit>().selectPayment(value),
        trailing: Radio<String>(value: value),
      ),
    );
  }

  Widget _walletOption(BuildContext context) {
    return BlocBuilder<WalletBloc, WalletState>(
      builder: (context, walletState) {
        final wallet = walletState.wallet;
        final balance = wallet?.balance ?? 0.0;
        // An unknown balance is treated as unusable, but not shown as ₹0.
        final insufficient = wallet == null || balance < totalCost;
        final balanceText = wallet != null
            ? 'Balance: ₹${balance.toStringAsFixed(2)}'
            : walletState.status == WalletStatus.error
                ? 'Balance unavailable'
                : 'Checking balance...';
        return BlocBuilder<PaymentSelectionCubit, PaymentSelectionState>(
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _OptionShell(
                selected: state.selectedPayment == value,
                dimmed: insufficient,
                icon: icon,
                title: title,
                subtitle: balanceText,
                subtitleColor:
                    insufficient ? context.cs.error : context.cs.primary,
                description: description,
                onTap: () {
                  if (!insufficient) {
                    context.read<PaymentSelectionCubit>().selectPayment(value);
                  } else if (wallet != null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Insufficient wallet balance')));
                  }
                },
                trailing: insufficient ? null : Radio<String>(value: value),
              ),
              if (wallet != null && insufficient)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: onAddMoney == null
                      ? Text(
                          'Add ₹${(totalCost - balance).toStringAsFixed(2)} more to pay with your wallet.',
                          style: context.ts.bodySmall
                              ?.copyWith(color: context.cs.error))
                      : OutlinedButton.icon(
                          onPressed: onAddMoney,
                          icon: const Icon(Icons.add),
                          label: Text(
                              'Add Money (₹${(totalCost - balance).toStringAsFixed(2)} needed)'),
                        ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _OptionShell extends StatelessWidget {
  final bool selected;
  final bool dimmed;
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? subtitleColor;
  final String description;
  final VoidCallback onTap;
  final Widget? trailing;

  const _OptionShell({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.onTap,
    this.dimmed = false,
    this.subtitleColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final radius = BorderRadius.circular(AppSpacing.cardRadius);
    final faded = cs.onSurface.withValues(alpha: 0.45);
    return Material(
      color: selected
          ? cs.primaryContainer.withValues(alpha: 0.45)
          : dimmed
              ? cs.surfaceContainerHighest.withValues(alpha: 0.4)
              : cs.surface,
      shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
              color: selected ? cs.primary : cs.outlineVariant,
              width: selected ? 2 : 1)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(children: [
            CircleAvatar(
              radius: 22,
              backgroundColor:
                  dimmed ? cs.surfaceContainerHighest : cs.primaryContainer,
              child: Icon(icon,
                  color: dimmed ? faded : cs.onPrimaryContainer, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: context.ts.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: dimmed ? faded : null)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: context.ts.bodySmall?.copyWith(
                          color: subtitleColor ?? cs.onSurfaceVariant,
                          fontWeight:
                              subtitleColor == null ? null : FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(description,
                      style: context.ts.labelSmall?.copyWith(
                          color: dimmed ? faded : cs.onSurfaceVariant)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ]),
        ),
      ),
    );
  }
}
