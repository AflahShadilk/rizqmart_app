import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/entities/main/payment_entity.dart';
import 'package:rizqmart/features/domain/entities/main/saved_card_entity.dart';
import 'package:rizqmart/features/domain/entities/main/wallet_entity.dart';
import 'package:rizqmart/features/domain/entities/main/wallet_transaction_entity.dart';
import 'package:rizqmart/features/domain/repositories/main/payment_repository.dart';
import 'package:rizqmart/features/domain/repositories/main/saved_card_repository.dart';
import 'package:rizqmart/features/domain/repositories/main/wallet_repository.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/clear_cart_item_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/add_saved_card_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/cancel_order_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/create_order_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/delete_saved_card_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/get_saved_cards_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/pay_with_cod_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/pay_with_stripe_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/pay_with_wallet_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/payment/refund_order_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wallet/credit_wallet_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wallet/get_wallet_balance_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wallet/get_wallet_transactions_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wallet/withdraw_wallet_amount_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/main/payment/payment_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/payment/saved_cards/saved_cards_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/wallet/wallet_bloc.dart';
import 'checkout_test_app.dart';
import 'home_test_app.dart';

OrderEntities paymentOrder({double total = 162}) => OrderEntities(
    orderId: '',
    userId: 'offline',
    items: [cartItem(homeProduct, 2)],
    subtotal: 180,
    deliveryFee: 0,
    discount: 38,
    totalCost: total,
    deliveryMethod: 'Standard delivery',
    paymentMethod: 'wallet',
    status: 'pending_payment',
    createdAt: DateTime(2026, 12, 11),
    deliveryAddress: 'Fixture address',
    couponId: 'coupon',
    couponName: 'OFFLINE10',
    discountAmount: 18);

SavedCardEntity fixtureCard(
        {String id = 'card',
        String last4 = '4242',
        int month = 12,
        int year = 2099}) =>
    SavedCardEntity(
        id: id,
        paymentMethodId: 'pm_$id',
        last4: last4,
        brand: 'visa',
        expiryMonth: month,
        expiryYear: year,
        cardHolderName: 'Offline User',
        cardColor: 0xFF1A1F71);

PaymentEntity fixturePayment(OrderEntities order, String method) =>
    PaymentEntity(
        paymentId: 'pi_fixture',
        orderId: order.orderId,
        userId: order.userId,
        amount: order.totalCost,
        method: method,
        status: 'completed',
        createdAt: DateTime(2026));

class PaymentFixtureRepository implements PaymentRepository {
  final created = <OrderEntities>[];
  final stripeCalls = <(OrderEntities, SavedCardEntity?)>[];
  Failure? createFailure;
  Failure? stripeFailure;
  Completer<void>? stripeGate;

  @override
  Future<Either<Failure, OrderEntities>> createOrder(
      OrderEntities order) async {
    if (createFailure != null) return Left(createFailure!);
    created.add(order);
    return Right(order);
  }

  @override
  Future<Either<Failure, PaymentEntity>> payWithStripe(OrderEntities order,
      {SavedCardEntity? savedCard}) async {
    stripeCalls.add((order, savedCard));
    await stripeGate?.future;
    if (stripeFailure != null) return Left(stripeFailure!);
    return Right(fixturePayment(order, 'stripe'));
  }

  @override
  Future<Either<Failure, PaymentEntity>> payWithCOD(
          OrderEntities order) async =>
      Right(fixturePayment(order, 'cod'));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class WalletFixtureRepository implements WalletRepository {
  double balance;
  Failure? loadFailure;
  final debits = <double>[];
  final withdrawals = <double>[];
  List<WalletTransactionEntity> transactions = const [];
  WalletFixtureRepository(this.balance);

  WalletTransactionEntity _tx(double amount, TransactionType type) =>
      WalletTransactionEntity(
          id: 'tx${debits.length + withdrawals.length}',
          walletId: 'offline',
          amount: amount,
          type: type,
          status: TransactionStatus.completed,
          description: 'Fixture',
          timestamp: DateTime(2026));

  @override
  Future<Either<Failure, WalletEntity>> getWalletBalance(String userId) async =>
      loadFailure != null
          ? Left(loadFailure!)
          : Right(WalletEntity(
              userId: userId,
              balance: balance,
              currency: 'INR',
              lastUpdated: DateTime(2026)));

  @override
  Future<Either<Failure, List<WalletTransactionEntity>>> getTransactions(
          String userId) async =>
      Right(transactions);

  @override
  Future<Either<Failure, WalletTransactionEntity>> debitWallet(
      {required String userId,
      required double amount,
      required String description,
      required String referenceId,
      required TransactionType type}) async {
    if (balance < amount) {
      return const Left(ServerFailure('Insufficient wallet balance'));
    }
    balance -= amount;
    debits.add(amount);
    return Right(_tx(amount, type));
  }

  @override
  Future<Either<Failure, WalletTransactionEntity>> requestWithdrawal(
      {required String userId, required double amount}) async {
    balance -= amount;
    withdrawals.add(amount);
    return Right(_tx(amount, TransactionType.withdrawal));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class SavedCardFixtureRepository implements SavedCardRepository {
  List<SavedCardEntity> cards = [fixtureCard()];
  Failure? loadFailure;
  final deleted = <String>[];

  @override
  Future<Either<Failure, List<SavedCardEntity>>> getSavedCards(
          String userId) async =>
      loadFailure != null ? Left(loadFailure!) : Right(cards);

  @override
  Future<Either<Failure, void>> deleteSavedCard(
      String cardId, String userId) async {
    deleted.add(cardId);
    cards = cards.where((card) => card.id != cardId).toList();
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class PaymentFixtures {
  final home = HomeFixtures();
  final payments = PaymentFixtureRepository();
  final wallet = WalletFixtureRepository(500);
  final cards = SavedCardFixtureRepository();
  final notified = <String>[];
  var _ids = 0;

  late final payment = PaymentBloc(
    createOrderUsecase: CreateOrderUsecase(payments),
    payWithStripeUseCase: PayWithStripeUseCase(payments),
    payWithCODUseCase: PayWithCODUseCase(payments),
    cancelOrderUseCase: CancelPaymentOrderUseCase(payments),
    refundOrderUseCase: RefundOrderUseCase(payments),
    payWithWalletUseCase: PayWithWalletUseCase(wallet),
    clearCartItemUsecase: ClearCartItemUsecase(home.cartRepository),
    newOrderId: () => 'order${++_ids}',
    notify: (orderId, userId) async => notified.add(orderId),
  );

  WalletBloc walletBloc() => WalletBloc(
      getWalletBalance: GetWalletBalanceUseCase(wallet),
      getWalletTransactions: GetWalletTransactionsUseCase(wallet),
      requestWithdrawal: RequestWithdrawalUseCase(wallet),
      creditWalletUseCase: CreditWalletUseCase(wallet));

  late final savedCards = SavedCardsBloc(
      getSavedCardsUseCase: GetSavedCardsUseCase(cards),
      addSavedCardUseCase: AddSavedCardUseCase(cards),
      deleteSavedCardUseCase: DeleteSavedCardUseCase(cards));

  Future<void> close() async {
    await payment.close();
    await savedCards.close();
    await home.close();
  }
}

Future<void> paymentSettle(WidgetTester tester) async {
  await tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
  await tester.pumpAndSettle();
}
