// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/di/register.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_event.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_state.dart';
import 'package:rizqmart/features/presentation/pages/main/wallet/withdraw_screen.dart';
import 'package:rizqmart/features/presentation/pages/main/wallet/widgets/wallet_balance_card.dart';
import 'package:rizqmart/features/presentation/pages/main/wallet/widgets/wallet_transaction_list.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'package:rizqmart/features/presentation/widgets/extensions/sized_box.dart';

// ---------------- Wallet Screen ----------------

/// A screen displaying the user's current wallet balance, recent transactions,
/// and options to add or withdraw funds.
class WalletScreen extends StatelessWidget {
  // ---------------- Variables ----------------

  final String userId;

  const WalletScreen({super.key, required this.userId});

  // ---------------- Helper Methods ----------------

  /// [context] must be below the page's [WalletBloc] provider.
  Future<void> _navigateToWithdraw(BuildContext context) async {
    final wallet = context.read<WalletBloc>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WithdrawScreen(userId: userId),
      ),
    );
    if (!wallet.isClosed) wallet.add(LoadWalletDataEvent(userId));
  }

  // ---------------- Build Method ----------------

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<WalletBloc>()..add(LoadWalletDataEvent(userId)),
      child: Scaffold(
        backgroundColor: context.cs.surface,
        appBar: AppBar(
          title: Text(
            'My Wallet',
            style: context.ts.headlineMedium,
          ),
          backgroundColor: context.cs.surface,
          elevation: 0,
          leading: IconButton(
            tooltip: 'Back',
            icon: Icon(Icons.arrow_back, color: context.cs.onSurface),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: BlocConsumer<WalletBloc, WalletState>(
          listener: (context, state) {
            if (state.errorMessage != null && state.wallet != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            }
          },
          builder: (context, state) {
            final wallet = state.wallet;
            if (wallet == null) {
              if (state.status == WalletStatus.error) {
                return AppStateView(
                  icon: Icons.cloud_off_outlined,
                  title: 'Unable to load your wallet',
                  message: 'Please check your connection and try again.',
                  isError: true,
                  actionLabel: 'Retry',
                  onAction: () => context
                      .read<WalletBloc>()
                      .add(LoadWalletDataEvent(userId)),
                );
              }
              return const Center(
                  child: CircularProgressIndicator(
                      semanticsLabel: 'Loading wallet'));
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<WalletBloc>().add(LoadWalletDataEvent(userId));
              },
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  // ---------------- Wallet Balance Card ----------------
                  WalletBalanceCard(
                    balance: wallet.balance,
                    onWithdraw: wallet.balance > 0
                        ? () => _navigateToWithdraw(context)
                        : null,
                  ),
                  24.h,

                  // ---------------- Transaction History ----------------
                  WalletTransactionList(
                    transactions: state.transactions,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
