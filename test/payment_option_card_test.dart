import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/domain/entities/main/wallet_entity.dart';
import 'package:rizqmart/features/domain/entities/main/wallet_transaction_entity.dart';
import 'package:rizqmart/features/domain/repositories/main/wallet_repository.dart';
import 'package:rizqmart/features/domain/usecase/main/wallet/credit_wallet_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wallet/get_wallet_balance_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wallet/get_wallet_transactions_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wallet/withdraw_wallet_amount_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_event.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_state.dart';
import 'package:rizqmart/features/presentation/cubits/payment/payment_selection_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/payment/payment_selection_state.dart';
import 'package:rizqmart/features/presentation/pages/main/payment/widgets/payment_option_card.dart';

class _WalletRepository extends Fake implements WalletRepository {
  final double balance;
  _WalletRepository(this.balance);

  @override
  Future<Either<Failure, WalletEntity>> getWalletBalance(String userId) async =>
      Right(WalletEntity(
          userId: userId,
          balance: balance,
          currency: 'INR',
          lastUpdated: DateTime(2026)));

  @override
  Future<Either<Failure, List<WalletTransactionEntity>>> getTransactions(
          String userId) async =>
      const Right([]);
}

Future<WalletBloc> walletWithBalance(double balance) async {
  final repo = _WalletRepository(balance);
  final bloc = WalletBloc(
    getWalletBalance: GetWalletBalanceUseCase(repo),
    getWalletTransactions: GetWalletTransactionsUseCase(repo),
    requestWithdrawal: RequestWithdrawalUseCase(repo),
    creditWalletUseCase: CreditWalletUseCase(repo),
  );
  final loaded =
      bloc.stream.firstWhere((state) => state.status == WalletStatus.loaded);
  bloc.add(LoadWalletDataEvent('offline-test-user'));
  await loaded;
  return bloc;
}

Widget paymentOptions(PaymentSelectionCubit selection, WalletBloc wallet) =>
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: selection),
        BlocProvider.value(value: wallet),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: BlocBuilder<PaymentSelectionCubit, PaymentSelectionState>(
            builder: (context, state) => RadioGroup<String>(
              groupValue: state.selectedPayment,
              onChanged: (value) {
                if (value != null) selection.selectPayment(value);
              },
              child: const SingleChildScrollView(
                child: Column(children: [
                  PaymentOptionCard(
                      title: 'Wallet',
                      subtitle: 'Balance',
                      description: 'Wallet payment',
                      value: 'wallet',
                      icon: Icons.account_balance_wallet_outlined,
                      totalCost: 100),
                  PaymentOptionCard(
                      title: 'Cash on Delivery',
                      subtitle: 'Pay on delivery',
                      description: 'Cash payment',
                      value: 'cod',
                      icon: Icons.money_outlined,
                      totalCost: 100),
                  PaymentOptionCard(
                      title: 'Stripe',
                      subtitle: 'Card',
                      description: 'Online payment',
                      value: 'stripe',
                      icon: Icons.credit_card_outlined,
                      totalCost: 100),
                ]),
              ),
            ),
          ),
        ),
      ),
    );

Finder radioFor(String value) => find.byWidgetPredicate(
      (widget) => widget is Radio<String> && widget.value == value,
    );

void main() {
  testWidgets('radio/card selection and keyboard navigation use one group',
      (tester) async {
    final selection = PaymentSelectionCubit();
    final wallet = await walletWithBalance(200);
    addTearDown(selection.close);
    addTearDown(wallet.close);
    await tester.pumpWidget(paymentOptions(selection, wallet));
    await tester.tap(radioFor('cod'));
    await tester.pumpAndSettle();
    expect(selection.state.selectedPayment, 'cod');
    final radioFocus = tester.widget<Focus>(find
        .descendant(
          of: radioFor('cod'),
          matching: find.byType(Focus),
        )
        .first);
    radioFocus.focusNode!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(selection.state.selectedPayment, 'stripe');
    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    expect(selection.state.selectedPayment, 'wallet');
  });

  testWidgets(
      'insufficient wallet cannot be selected and COD remains available',
      (tester) async {
    final selection = PaymentSelectionCubit();
    final wallet = await walletWithBalance(20);
    addTearDown(selection.close);
    addTearDown(wallet.close);
    await tester.pumpWidget(paymentOptions(selection, wallet));
    expect(radioFor('wallet'), findsNothing);
    await tester.tap(find.text('Wallet'));
    await tester.pump();
    expect(selection.state.selectedPayment, isEmpty);
    expect(find.text('Insufficient wallet balance'), findsOneWidget);
    await tester.tap(radioFor('cod'));
    await tester.pump();
    expect(selection.state.selectedPayment, 'cod');
  });
}
