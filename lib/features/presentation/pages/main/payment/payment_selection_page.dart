import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/core/theme/color_getter.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/presentation/cubits/payment/payment_selection_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/payment/payment_selection_state.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/reusable_main_button.dart';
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
import 'package:rizqmart/features/presentation/widgets/extensions/sized_box.dart';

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

  // ---------------- Build Method ----------------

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
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Select Payment Method'),
          elevation: 0,
        ),
        body: BlocBuilder<PaymentSelectionCubit, PaymentSelectionState>(
          builder: (context, state) {
            return RadioGroup<String>(
              groupValue: state.selectedPayment,
              onChanged: (value) {
                if (value != null) {
                  context.read<PaymentSelectionCubit>().selectPayment(value);
                }
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---------------- Order Summary ----------------
                    PaymentSelectionOrderSummary(
                      totalCost: widget.order.totalCost,
                    ),
                    32.h,

                    // ---------------- Saved Cards Section ----------------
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
                      24.h,
                    ],
                    if (state.savedCards.isNotEmpty) ...[
                      Text(
                        'Saved Cards',
                        style: context.ts.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      16.h,
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.savedCards.length,
                        itemBuilder: (context, index) {
                          final card = state.savedCards[index];
                          final isSelected =
                              state.selectedPayment == 'saved_card' &&
                                  state.selectedSavedCard == card;

                          return UserCardWidget(
                            card: card,
                            isSelected: isSelected,
                            onTap: isCardExpired(card, DateTime.now())
                                ? null
                                : () => context
                                    .read<PaymentSelectionCubit>()
                                    .selectSavedCard(card),
                          );
                        },
                      ),
                      32.h,
                    ],

                    // ---------------- Other Payment Methods ----------------
                    Text(
                      'Other Payment Methods',
                      style: context.ts.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    16.h,
                    PaymentOptionCard(
                      title: 'My Wallet',
                      subtitle: 'Use your wallet balance',
                      description: 'Fast and secure payment',
                      value: 'wallet',
                      icon: Icons.account_balance_wallet,
                      totalCost: widget.order.totalCost,
                    ),
                    16.h,
                    PaymentOptionCard(
                      title: 'Cash on Delivery',
                      subtitle: 'Pay when you receive your order',
                      description: 'No upfront payment required',
                      value: 'cod',
                      icon: Icons.money,
                      totalCost: widget.order.totalCost,
                    ),
                    16.h,
                    PaymentOptionCard(
                      title: 'Card',
                      subtitle: 'Pay securely with Stripe',
                      description:
                          'Enter card details in Stripe\'s secure form',
                      value: 'stripe',
                      icon: Icons.credit_card,
                      totalCost: widget.order.totalCost,
                    ),
                    32.h,

                    // ---------------- Continue Button ----------------
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: MainButton(
                        label: 'Continue to Payment',
                        onPress: state.selectedPayment.isNotEmpty &&
                                (state.selectedPayment != 'saved_card' ||
                                    state.selectedSavedCard != null)
                            ? () => _proceedToPayment(context,
                                state.selectedPayment, state.selectedSavedCard)
                            : null,
                        color: context.cs.success,
                        textColor: context.cs.surface,
                      ),
                    ),
                    16.h,

                    // ---------------- Payment Info Banner ----------------
                    const PaymentInfoBanner(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
