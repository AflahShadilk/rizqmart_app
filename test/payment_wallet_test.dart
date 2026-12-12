import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/di/register.dart';
import 'package:rizqmart/features/domain/entities/main/wallet_transaction_entity.dart';
import 'package:rizqmart/features/presentation/bloc/main/payment/payment_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/payment/payment_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/payment/payment_state.dart';
import 'package:rizqmart/features/presentation/bloc/payment/saved_cards/saved_cards_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_event.dart';
import 'package:rizqmart/features/presentation/cubits/payment/payment_selection_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/payment/payment_processing_page.dart';
import 'package:rizqmart/features/presentation/pages/main/payment/widgets/payment_option_card.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/payment/saved_cards_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/payment/widgets/user_card_widget.dart';
import 'package:rizqmart/features/presentation/pages/main/wallet/wallet_screen.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'helpers/payment_test_app.dart';

Future<PaymentState> settled(PaymentBloc bloc) => bloc.stream
    .firstWhere((s) => s is PaymentSuccessState || s is PaymentFailedState);

Widget themed(Widget child, {List<BlocProvider> providers = const []}) {
  final app = MaterialApp(
    theme: AppTheme.light,
    onGenerateRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (_) => settings.name == '/'
            ? child
            : Scaffold(body: Text('Route ${settings.name}'))),
  );
  return providers.isEmpty
      ? app
      : MultiBlocProvider(providers: providers, child: app);
}

void main() {
  group('payment bloc', () {
    late PaymentFixtures fixtures;
    setUp(() => fixtures = PaymentFixtures());
    tearDown(() => fixtures.close());

    void start(String method) => fixtures.payment.add(InitializePaymentEvent(
        order: paymentOrder().copyWith(paymentMethod: method),
        paymentMethod: method,
        savedCard: method == 'saved_card' ? fixtureCard() : null));

    test('COD creates the order, confirms it and clears the cart', () async {
      start('cod');
      final done = settled(fixtures.payment);
      fixtures.payment.add(const ProcessPaymentEvent('cod'));
      expect(await done, isA<PaymentSuccessState>());
      expect(fixtures.payments.created.single.orderId, 'order1');
      expect(fixtures.payments.created.single.couponId, 'coupon');
      expect(fixtures.home.cartRepository.actions, contains('clear'));
      expect(fixtures.notified, ['order1']);
    });

    test('a cancelled card payment creates no order and can be retried',
        () async {
      fixtures.payments.stripeFailure =
          const ServerFailure('Payment cancelled by the user.');
      start('stripe');
      final done = settled(fixtures.payment);
      fixtures.payment.add(const ProcessPaymentEvent('stripe'));
      final state = await done as PaymentFailedState;
      expect(state.message, 'Payment was cancelled by the user.');
      expect(state.paymentTaken, isFalse);
      expect(fixtures.payments.created, isEmpty);
      expect(fixtures.home.cartRepository.actions, isEmpty);
    });

    test('a paid order is saved as paid with the saved card used', () async {
      start('saved_card');
      final done = settled(fixtures.payment);
      fixtures.payment.add(const ProcessPaymentEvent('saved_card'));
      expect(await done, isA<PaymentSuccessState>());
      expect(fixtures.payments.stripeCalls.single.$2?.id, 'card');
      expect(fixtures.payments.created.single.paymentStatus, 'success');
    });

    test('double taps charge once', () async {
      fixtures.payments.stripeGate = Completer<void>();
      start('stripe');
      await fixtures.payment.stream
          .firstWhere((s) => s is PaymentMethodSelectedState);
      fixtures.payment
        ..add(const ProcessPaymentEvent('stripe'))
        ..add(const ProcessPaymentEvent('stripe'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final done = settled(fixtures.payment);
      fixtures.payments.stripeGate!.complete();
      expect(await done, isA<PaymentSuccessState>());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(fixtures.payments.stripeCalls, hasLength(1));
      expect(fixtures.payments.created, hasLength(1));
    });

    test('an order that fails to save after payment is not retryable',
        () async {
      fixtures.payments.createFailure = const NetworkFailure('offline');
      start('wallet');
      final done = settled(fixtures.payment);
      fixtures.payment.add(const ProcessPaymentEvent('wallet'));
      final state = await done as PaymentFailedState;
      expect(state.paymentTaken, isTrue);
      expect(state.message, contains('do not pay again'));
      expect(state.message, contains('order1'));
      expect(fixtures.wallet.debits, [162]);
      expect(fixtures.home.cartRepository.actions, isEmpty);
    });

    test('insufficient wallet balance fails without an order', () async {
      fixtures.wallet.balance = 50;
      start('wallet');
      final done = settled(fixtures.payment);
      fixtures.payment.add(const ProcessPaymentEvent('wallet'));
      final state = await done as PaymentFailedState;
      expect(state.message, contains('Insufficient'));
      expect(state.paymentTaken, isFalse);
      expect(fixtures.payments.created, isEmpty);
    });
  });

  test('choosing another method drops the selected saved card', () {
    final selection = PaymentSelectionCubit();
    selection.selectSavedCard(fixtureCard());
    expect(selection.state.selectedSavedCard, isNotNull);
    selection.selectPayment('stripe');
    expect(selection.state.selectedPayment, 'stripe');
    expect(selection.state.selectedSavedCard, isNull);
    selection.close();
  });

  test('card expiry is checked through the end of the month', () {
    final now = DateTime(2026, 12, 11);
    expect(isCardExpired(fixtureCard(month: 12, year: 2026), now), isFalse);
    expect(isCardExpired(fixtureCard(month: 11, year: 2026), now), isTrue);
    expect(isCardExpired(fixtureCard(month: 1, year: 27), now), isFalse);
    expect(isCardExpired(fixtureCard(month: 0, year: 0), now), isTrue);
    expect(cardExpiryLabel(fixtureCard(month: 0, year: 0)), '--/--');
    expect(cardExpiryLabel(fixtureCard(month: 3, year: 2030)), '03/30');
  });

  group('payment page', () {
    late PaymentFixtures fixtures;
    setUp(() => fixtures = PaymentFixtures());
    tearDown(() => fixtures.close());

    Future<void> open(WidgetTester tester, String method) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(themed(
          PaymentProcessingPage(
              order: paymentOrder().copyWith(paymentMethod: method),
              paymentMethod: method),
          providers: [
            BlocProvider<PaymentBloc>.value(value: fixtures.payment)
          ]));
      await paymentSettle(tester);
    }

    Future<void> pay(WidgetTester tester) async {
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tap(find.text('Pay ₹162.00'));
      await paymentSettle(tester);
    }

    testWidgets('summary does not double count discounts', (tester) async {
      await open(tester, 'wallet');
      expect(find.text('Wallet'), findsOneWidget);
      expect(find.text('₹180.00'), findsOneWidget);
      expect(find.text('Coupon (OFFLINE10)'), findsOneWidget);
      expect(find.text('-₹18.00'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('₹162.00'), findsOneWidget);
      expect(find.textContaining('UPI'), findsNothing);
    });

    testWidgets('a cancelled payment can be retried from the confirmation',
        (tester) async {
      fixtures.payments.stripeFailure =
          const ServerFailure('Payment cancelled by the user.');
      await open(tester, 'stripe');
      expect(find.text('Secure Payment'), findsOneWidget);
      await pay(tester);
      expect(find.text('Payment Failed'), findsOneWidget);
      await tester.tap(find.text('Try Again'));
      await paymentSettle(tester);
      expect(find.text('Pay ₹162.00'), findsOneWidget);
    });

    testWidgets('a charged payment without a saved order offers no retry',
        (tester) async {
      fixtures.payments.createFailure = const NetworkFailure('offline');
      await open(tester, 'wallet');
      await pay(tester);
      expect(find.text('Order not saved'), findsOneWidget);
      expect(find.text('Try Again'), findsNothing);
      expect(find.textContaining('do not pay again'), findsWidgets);
    });

    for (final dark in [false, true]) {
      testWidgets('confirmation fits 320px at 200% text, dark=$dark',
          (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(BlocProvider<PaymentBloc>.value(
            value: fixtures.payment,
            child: MaterialApp(
                theme: dark ? AppTheme.dark : AppTheme.light,
                builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: const TextScaler.linear(2)),
                    child: child!),
                home: PaymentProcessingPage(
                    order: paymentOrder(), paymentMethod: 'stripe'))));
        await paymentSettle(tester);
        expect(find.text('Order Summary'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('back is blocked while a payment is running', (tester) async {
      fixtures.payments.stripeGate = Completer<void>();
      await open(tester, 'stripe');
      await tester.tap(find.byType(Checkbox));
      await tester.pump();
      await tester.tap(find.text('Pay ₹162.00'));
      await tester.pump();
      await tester.pump();
      expect(tester.widget<PopScope>(find.byType(PopScope)).canPop, isFalse);
      fixtures.payments.stripeGate!.complete();
      await paymentSettle(tester);
      expect(find.text('Route ${AppRoutes.orderSuccess}'), findsOneWidget);
    });
  });

  group('wallet', () {
    late PaymentFixtures fixtures;
    setUp(() {
      fixtures = PaymentFixtures();
      sl.registerFactory<WalletBloc>(fixtures.walletBloc);
    });
    tearDown(() async {
      await sl.reset();
      await fixtures.close();
    });

    testWidgets('load failure shows retry instead of a zero balance',
        (tester) async {
      fixtures.wallet.loadFailure = const NetworkFailure('offline');
      await tester.pumpWidget(themed(const WalletScreen(userId: 'offline')));
      await paymentSettle(tester);
      expect(find.text('Unable to load your wallet'), findsOneWidget);
      expect(find.textContaining('₹ 0.00'), findsNothing);
      fixtures.wallet.loadFailure = null;
      await tester.tap(find.text('Retry'));
      await paymentSettle(tester);
      expect(find.text('₹ 500.00'), findsOneWidget);
    });

    testWidgets('transactions are grouped by month with signed amounts',
        (tester) async {
      WalletTransactionEntity tx(String id, double amount, TransactionType type,
              TransactionStatus status, DateTime at) =>
          WalletTransactionEntity(
              id: id,
              walletId: 'offline',
              amount: amount,
              type: type,
              status: status,
              description: 'Fixture $id',
              timestamp: at);
      fixtures.wallet.transactions = [
        tx('a', 50, TransactionType.refund, TransactionStatus.completed,
            DateTime(2026, 12, 3)),
        tx('b', 20, TransactionType.withdrawal, TransactionStatus.pending,
            DateTime(2026, 11, 20)),
      ];
      await tester.pumpWidget(themed(const WalletScreen(userId: 'offline')));
      await paymentSettle(tester);
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('November 2026'), findsOneWidget);
      expect(find.text('+ ₹50.00'), findsOneWidget);
      expect(find.text('- ₹20.00'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
    });

    for (final dark in [false, true]) {
      testWidgets('wallet fits 320px at 200% text, dark=$dark', (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        fixtures.wallet.transactions = [
          WalletTransactionEntity(
              id: 'a',
              walletId: 'offline',
              amount: 1234.5,
              type: TransactionType.refund,
              status: TransactionStatus.failed,
              description: 'Refund for a long order description',
              timestamp: DateTime(2026, 12, 3)),
        ];
        await tester.pumpWidget(MaterialApp(
            theme: dark ? AppTheme.dark : AppTheme.light,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: child!),
            home: const WalletScreen(userId: 'offline')));
        await paymentSettle(tester);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('zero balance cannot be withdrawn', (tester) async {
      fixtures.wallet.balance = 0;
      await tester.pumpWidget(themed(const WalletScreen(userId: 'offline')));
      await paymentSettle(tester);
      final button = find.ancestor(
          of: find.text('Withdraw Funds'),
          matching: find.byWidgetPredicate((w) => w is ElevatedButton));
      expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
    });

    testWidgets('withdrawal validates the amount and refreshes the wallet',
        (tester) async {
      await tester.pumpWidget(themed(const WalletScreen(userId: 'offline')));
      await paymentSettle(tester);
      await tester.tap(find.text('Withdraw Funds'));
      await paymentSettle(tester);
      await tester.enterText(find.byType(TextFormField), '1.234');
      await tester.tap(find.text('Submit Request'));
      await tester.pump();
      expect(find.text('Enter an amount like 250 or 250.50'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '600');
      await tester.tap(find.text('Submit Request'));
      await tester.pump();
      expect(find.textContaining('Insufficient balance'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '200');
      await tester.tap(find.text('Submit Request'));
      await paymentSettle(tester);
      expect(fixtures.wallet.withdrawals, [200]);
      expect(find.text('₹ 300.00'), findsOneWidget);
    });

    testWidgets('payment option explains a short wallet without Add money',
        (tester) async {
      fixtures.wallet.balance = 20;
      final wallet = fixtures.walletBloc();
      final selection = PaymentSelectionCubit();
      addTearDown(wallet.close);
      addTearDown(selection.close);
      await tester.pumpWidget(themed(
          const Scaffold(
            body: RadioGroup<String>(
              onChanged: _ignore,
              child: PaymentOptionCard(
                  title: 'My Wallet',
                  subtitle: 'Balance',
                  description: 'Wallet payment',
                  value: 'wallet',
                  icon: Icons.account_balance_wallet,
                  totalCost: 100),
            ),
          ),
          providers: [
            BlocProvider<WalletBloc>.value(value: wallet),
            BlocProvider<PaymentSelectionCubit>.value(value: selection),
          ]));
      await tester.pump();
      expect(find.text('Checking balance...'), findsOneWidget);
      wallet.add(LoadWalletDataEvent('offline'));
      await paymentSettle(tester);
      expect(find.text('Balance: ₹20.00'), findsOneWidget);
      expect(find.text('Add ₹80.00 more to pay with your wallet.'),
          findsOneWidget);
      expect(find.textContaining('Add Money'), findsNothing);
    });
  });

  group('saved cards', () {
    late PaymentFixtures fixtures;
    setUp(() => fixtures = PaymentFixtures());
    tearDown(() => fixtures.close());

    Widget page() =>
        themed(SavedCardsPage(auth: fixtures.home.auth), providers: [
          BlocProvider<SavedCardsBloc>.value(value: fixtures.savedCards)
        ]);

    testWidgets(
        'shows masked cards, marks expired ones and removes with '
        'confirmation', (tester) async {
      fixtures.cards.cards = [
        fixtureCard(),
        fixtureCard(id: 'old', last4: '1111', month: 1, year: 2020),
      ];
      await tester.pumpWidget(page());
      await paymentSettle(tester);
      expect(find.text('**** **** **** 4242'), findsOneWidget);
      expect(find.text('Expired 01/20'), findsOneWidget);
      expect(find.textContaining('Card numbers are handled by Stripe'),
          findsOneWidget);
      await tester.tap(find.byTooltip('Remove card ending 1111'));
      await paymentSettle(tester);
      await tester.tap(find.text('Cancel'));
      await paymentSettle(tester);
      expect(fixtures.cards.deleted, isEmpty);
      await tester.tap(find.byTooltip('Remove card ending 1111'));
      await paymentSettle(tester);
      await tester.tap(find.text('Remove'));
      await paymentSettle(tester);
      expect(fixtures.cards.deleted, ['old']);
      expect(find.text('**** **** **** 1111'), findsNothing);
      // Let the confirmation toast finish.
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('load failure can be retried', (tester) async {
      fixtures.cards.loadFailure = const NetworkFailure('offline');
      await tester.pumpWidget(page());
      await paymentSettle(tester);
      expect(find.text('Unable to load saved cards'), findsOneWidget);
      fixtures.cards.loadFailure = null;
      await tester.tap(find.text('Retry'));
      await paymentSettle(tester);
      expect(find.text('**** **** **** 4242'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
    });
  });
}

void _ignore(String? _) {}
