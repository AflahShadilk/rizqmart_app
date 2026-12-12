import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/presentation/cubits/payment/payment_selection_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/payment/payment_selection_state.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_event.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rizqmart/di/register.dart';
import 'package:rizqmart/features/domain/entities/main/saved_card_entity.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/get_saved_cards_usecase.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/payment/widgets/user_card_widget.dart';
import 'package:rizqmart/features/presentation/pages/main/payment/widgets/payment_selection_order_summary.dart';
import 'package:rizqmart/features/presentation/pages/main/payment/widgets/payment_option_card.dart';
import 'package:rizqmart/features/presentation/pages/main/payment/widgets/payment_info_banner.dart';
import 'package:rizqmart/features/presentation/widgets/common/sticky_total_bar.dart';

// ---------------- Payment Selection Page ----------------

/// A page allowing users to choose their preferred payment method for an order,
/// including saved cards, wallet, COD, or Stripe.
class PaymentSelectionPage extends StatefulWidget {
  final OrderEntities order;

  const PaymentSelectionPage({
    super.key,
    required this.order,
  });

  @override
  State<PaymentSelectionPage> createState() => _PaymentSelectionPageState();
}

class _PaymentSelectionPageState extends State<PaymentSelectionPage> {
  // ---------------- Variables ----------------

  late final String userId;

  // ---------------- Init State ----------------

  @override
  void initState() {
    super.initState();
    userId = FirebaseAuth.instance.currentUser?.uid ?? '';
  }

  // ---------------- Helper Methods ----------------

  void _proceedToPayment(BuildContext context, String selectedPayment,
      SavedCardEntity? savedCard) {
    Navigator.pushNamed(
      context,
      AppRoutes.paymentProcessing,
      arguments: {
        // Checkout no longer picks a method, so record the one chosen here.
        // Saved cards are charged through Stripe and stored as such.
        'order': widget.order.copyWith(
            paymentMethod:
                selectedPayment == 'saved_card' ? 'stripe' : selectedPayment),
        'paymentMethod': selectedPayment,
        'savedCard': savedCard,
      },
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Semantics(
          header: true,
          child: Text(text,
              style: context.ts.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => PaymentSelectionCubit(
            getSavedCardsUseCase: sl<GetSavedCardsUseCase>(),
          )..loadSavedCards(userId),
        ),
        BlocProvider(
          create: (context) =>
              sl<WalletBloc>()..add(LoadWalletDataEvent(userId)),
        ),
      ],
      child: BlocBuilder<PaymentSelectionCubit, PaymentSelectionState>(
        builder: (context, state) {
          final ready = state.selectedPayment.isNotEmpty &&
              (state.selectedPayment != 'saved_card' ||
                  state.selectedSavedCard != null);
          return Scaffold(
            appBar: AppBar(title: const Text('Payment method')),
            bottomNavigationBar: StickyTotalBar(
              label: 'To pay',
              amount: widget.order.totalCost,
              note: ready ? null : 'Choose how you want to pay',
              noteColor: context.cs.onSurfaceVariant,
              onPressed: ready
                  ? () => _proceedToPayment(
                      context, state.selectedPayment, state.selectedSavedCard)
                  : null,
              action: const Text('Continue'),
            ),
            body: RadioGroup<String>(
              groupValue: state.selectedPayment,
              onChanged: (value) {
                if (value != null) {
                  context.read<PaymentSelectionCubit>().selectPayment(value);
                }
              },
              child: ListView(
                padding: context.pagePadding,
                children: [
                  PaymentSelectionOrderSummary(
                      totalCost: widget.order.totalCost),
                  const SizedBox(height: AppSpacing.xl),
                  if (state.errorMessage != null &&
                      state.savedCards.isEmpty) ...[
                    Row(children: [
                      Expanded(
                        child: Text('Saved cards could not be loaded.',
                            style: context.ts.bodyMedium
                                ?.copyWith(color: context.cs.error)),
                      ),
                      TextButton(
                        onPressed: () => context
                            .read<PaymentSelectionCubit>()
                            .loadSavedCards(userId),
                        child: const Text('Retry'),
                      ),
                    ]),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (state.savedCards.isNotEmpty) ...[
                    _heading(context, 'Saved cards'),
                    for (final card in state.savedCards)
                      UserCardWidget(
                        card: card,
                        isSelected: state.selectedPayment == 'saved_card' &&
                            state.selectedSavedCard == card,
                        onTap: isCardExpired(card, DateTime.now())
                            ? null
                            : () => context
                                .read<PaymentSelectionCubit>()
                                .selectSavedCard(card),
                      ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                  _heading(context, 'Other ways to pay'),
                  PaymentOptionCard(
                    title: 'My Wallet',
                    subtitle: 'Use your wallet balance',
                    description: 'Fast and secure payment',
                    value: 'wallet',
                    icon: Icons.account_balance_wallet_outlined,
                    totalCost: widget.order.totalCost,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PaymentOptionCard(
                    title: 'Cash on Delivery',
                    subtitle: 'Pay when you receive your order',
                    description: 'No upfront payment required',
                    value: 'cod',
                    icon: Icons.payments_outlined,
                    totalCost: widget.order.totalCost,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PaymentOptionCard(
                    title: 'Card',
                    subtitle: 'Pay securely with Stripe',
                    description: 'Enter card details in Stripe\'s secure form',
                    value: 'stripe',
                    icon: Icons.credit_card,
                    totalCost: widget.order.totalCost,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const PaymentInfoBanner(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
