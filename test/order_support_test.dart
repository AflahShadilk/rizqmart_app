import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/presentation/pages/main/order/widgets/order_card.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/domain/entities/main/message_entity.dart';
import 'package:rizqmart/features/domain/usecase/main/order/cancel_order_usecase.dart';
import 'package:rizqmart/features/domain/utils/order/order_progress.dart';
import 'package:rizqmart/features/presentation/bloc/main/chat/chat_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/chat/chat_state.dart';
import 'package:rizqmart/features/presentation/pages/main/chat/widgets/chat_date_divider.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'helpers/order_test_app.dart';

MessageEntity msg(String id, String sender, String text, DateTime at) =>
    MessageEntity(id: id, senderId: sender, text: text, timestamp: at);

Future<void> pumpOrders(WidgetTester tester, OrderFixtures fixtures,
    {RouteSettings initial = const RouteSettings(name: AppRoutes.orders),
    Size size = const Size(420, 1400),
    double textScale = 1,
    bool dark = false,
    bool settle = true,
    String? Function()? user}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(OrderTestApp(
      fixtures: fixtures,
      initial: initial,
      textScale: textScale,
      dark: dark,
      currentUserId: user));
  if (settle) {
    await orderSettle(tester);
  } else {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }
}

Finder semantics(Object label) => find.byWidgetPredicate((widget) =>
    widget is Semantics &&
    widget.properties.label != null &&
    (label is RegExp
        ? label.hasMatch(widget.properties.label!)
        : widget.properties.label == label));

RouteSettings details(order) =>
    RouteSettings(name: AppRoutes.orderDetails, arguments: order);

void main() {
  group('order status', () {
    test('maps stored statuses to groups, labels and steps', () {
      expect(OrderProgress.of('pending').step, 0);
      expect(OrderProgress.of('Confirmed').label, 'Confirmed');
      expect(OrderProgress.of('processed').step, 1);
      expect(OrderProgress.of('out_for_delivery').step, 3);
      expect(OrderProgress.of('delivered').group, OrderGroup.completed);
      expect(OrderProgress.of('refunded').group, OrderGroup.cancelled);
      expect(OrderProgress.of('pending_payment').step, isNull);
      expect(OrderProgress.of('on_hold').label, 'On hold');
      expect(OrderProgress.of('on_hold').group, OrderGroup.active);
      expect(OrderProgress.of('').label, 'Unknown');
    });

    test('only orders that have not shipped can be cancelled', () {
      for (final status in ['pending', 'confirmed', 'processing']) {
        expect(OrderProgress.of(status).canCancel, isTrue, reason: status);
      }
      for (final status in [
        'pending_payment',
        'shipped',
        'out_for_delivery',
        'delivered',
        'cancelled'
      ]) {
        expect(OrderProgress.of(status).canCancel, isFalse, reason: status);
      }
    });

    test('refunds only completed prepaid payments', () {
      expect(refundsToWallet(fixtureOrder()), isFalse);
      expect(
          refundsToWallet(
              fixtureOrder(method: 'stripe', paymentStatus: 'success')),
          isTrue);
      expect(
          refundsToWallet(
              fixtureOrder(method: 'wallet', paymentStatus: 'failed')),
          isFalse);
      expect(paymentMethodLabel('cod'), 'Cash on delivery');
      expect(paymentStatusLabel(fixtureOrder()), 'Pay on delivery');
      expect(shortOrderId('abc'), 'ABC');
    });
  });

  group('cancel use case', () {
    test('rejects shipped orders without touching order or wallet', () async {
      final fixtures = OrderFixtures([fixtureOrder(status: 'shipped')]);
      final result = await CancelOrderUsecase(fixtures.orders, fixtures.wallet)
          .call('order12345678');
      expect(result.isLeft(), isTrue);
      expect(fixtures.orders.cancelled, isEmpty);
      expect(fixtures.wallet.credits, isEmpty);
    });

    test('cash on delivery is cancelled without a refund', () async {
      final fixtures = OrderFixtures([fixtureOrder()]);
      final result = await CancelOrderUsecase(fixtures.orders, fixtures.wallet)
          .call('order12345678');
      expect(result, const Right<Failure, void>(null));
      expect(fixtures.orders.cancelled, ['order12345678']);
      expect(fixtures.wallet.credits, isEmpty);
    });

    test('paid order is cancelled first, then refunded once', () async {
      final fixtures = OrderFixtures(
          [fixtureOrder(method: 'stripe', paymentStatus: 'success')]);
      final usecase = CancelOrderUsecase(fixtures.orders, fixtures.wallet);
      expect((await usecase.call('order12345678')).isRight(), isTrue);
      expect(fixtures.wallet.credits, [('order12345678', 160.0)]);
      // A repeated request finds the order cancelled and credits nothing.
      expect((await usecase.call('order12345678')).isLeft(), isTrue);
      expect(fixtures.wallet.credits, hasLength(1));
    });

    test('failed cancel never credits; failed refund is reported', () async {
      final fixtures = OrderFixtures(
          [fixtureOrder(method: 'wallet', paymentStatus: 'success')]);
      fixtures.orders.cancelFailure = const ServerFailure('offline');
      final usecase = CancelOrderUsecase(fixtures.orders, fixtures.wallet);
      expect((await usecase.call('order12345678')).isLeft(), isTrue);
      expect(fixtures.wallet.credits, isEmpty);

      fixtures.orders.cancelFailure = null;
      fixtures.wallet.creditFailure = const ServerFailure('offline');
      final result = await usecase.call('order12345678');
      expect(result.fold((f) => f.message, (_) => ''),
          contains('Order cancelled, but the wallet refund'));
    });
  });

  group('orders page', () {
    testWidgets('groups orders into tabs with counts and real totals',
        (tester) async {
      final fixtures = OrderFixtures([
        fixtureOrder(id: 'activeorder1'),
        fixtureOrder(id: 'doneorder001', status: 'delivered'),
        fixtureOrder(id: 'oldcancel001', status: 'cancelled'),
        fixtureOrder(id: 'refunded0001', status: 'refunded'),
      ]);
      addTearDown(fixtures.close);
      await pumpOrders(tester, fixtures);

      expect(find.text('Active (1)'), findsOneWidget);
      expect(find.text('Completed (1)'), findsOneWidget);
      expect(find.text('Cancelled (2)'), findsOneWidget);
      expect(find.text('Order #ACTIVEOR'), findsOneWidget);
      expect(find.text('₹160.00'), findsOneWidget);
      expect(find.text('Cash on delivery'), findsOneWidget);
      expect(find.text('2 items'), findsOneWidget);

      await tester.tap(find.text('Cancelled (2)'));
      await tester.pumpAndSettle();
      expect(find.text('Refunded'), findsOneWidget);
      expect(find.text('Order #OLDCANCE'), findsOneWidget);
    });

    testWidgets('cards show the first three product photos and a count',
        (tester) async {
      final base = fixtureOrder();
      final item = base.items.first;
      final order = base.copyWith(items: [
        for (var i = 0; i < 5; i++)
          CartEntities(
              id: 'p$i',
              name: 'Product $i',
              brand: item.brand,
              description: null,
              variantDetails: item.variantDetails,
              count: 1,
              variantIndex: 0,
              userId: item.userId,
              priceAtPurchase: 90),
      ]);
      final fixtures = OrderFixtures([order]);
      addTearDown(fixtures.close);
      await pumpOrders(tester, fixtures);
      expect(
          find.descendant(
              of: find.byType(OrderCard), matching: find.byType(ProductImage)),
          findsNWidgets(3));
      expect(find.text('+2'), findsOneWidget);
      expect(find.text('View details'), findsOneWidget);
    });

    testWidgets('empty tab, empty history and load error states',
        (tester) async {
      final fixtures = OrderFixtures([fixtureOrder()]);
      addTearDown(fixtures.close);
      await pumpOrders(tester, fixtures);
      await tester.tap(find.text('Completed (0)'));
      await tester.pumpAndSettle();
      expect(find.text('No completed orders'), findsOneWidget);

      fixtures.orders.loadFailure = const NetworkFailure('No connection');
      await tester.pumpWidget(const SizedBox());
      await pumpOrders(tester, fixtures);
      expect(find.text('Could not load your orders'), findsOneWidget);
      fixtures.orders.loadFailure = null;
      fixtures.orders.orders = [];
      await tester.tap(find.text('Retry'));
      await orderSettle(tester);
      expect(find.text('No orders yet'), findsOneWidget);
    });

    testWidgets('a card opens its details', (tester) async {
      final fixtures = OrderFixtures([fixtureOrder()]);
      addTearDown(fixtures.close);
      await pumpOrders(tester, fixtures);
      await tester.tap(find.text('Order #ORDER123'));
      await orderSettle(tester);
      expect(find.text('Order details'), findsOneWidget);
    });
  });

  group('order details', () {
    testWidgets('shows real delivery data, bill and no invented partner',
        (tester) async {
      final fixtures = OrderFixtures([fixtureOrder(status: 'shipped')]);
      addTearDown(fixtures.close);
      await pumpOrders(tester, fixtures,
          initial: details(fixtureOrder(status: 'shipped')));

      expect(semantics('Status: Shipped'), findsOneWidget);
      expect(find.text('Delivery progress'), findsOneWidget);
      expect(semantics('Shipped, current step'), findsOneWidget);
      expect(semantics('Delivered, pending'), findsOneWidget);
      expect(find.text('Fixture House, Offline Street'), findsOneWidget);
      expect(find.text('Cash on delivery · Pay on delivery'), findsOneWidget);
      expect(find.text('Qty 2 · 1 kg · ₹90.00 each'), findsOneWidget);
      expect(find.text('₹180.00'), findsNWidgets(2));
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('-₹20.00'), findsOneWidget);
      expect(find.text('₹160.00'), findsOneWidget);
      expect(find.text('You saved ₹40.00 on this order'), findsOneWidget);
      expect(find.textContaining('Partner'), findsNothing);
      expect(find.textContaining('★'), findsNothing);
      expect(find.text('Cancel order'), findsNothing);
      expect(find.text('Add Review'), findsNothing);
    });

    testWidgets('delivered order offers reviews; unpaid order explains state',
        (tester) async {
      final fixtures = OrderFixtures([]);
      addTearDown(fixtures.close);
      await pumpOrders(tester, fixtures,
          initial: details(fixtureOrder(status: 'delivered')));
      expect(find.text('Add Review'), findsOneWidget);
      expect(semantics('Delivered, current step'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await pumpOrders(tester, fixtures,
          initial: details(fixtureOrder(
              status: 'pending_payment',
              method: 'stripe',
              paymentStatus: 'failed')));
      expect(find.text('Payment has not been completed for this order yet.'),
          findsOneWidget);
      expect(find.text('Retry payment'), findsOneWidget);
      expect(find.text('Cancel order'), findsNothing);
    });

    testWidgets('cancel waits for the result and refunds paid orders',
        (tester) async {
      final order = fixtureOrder(method: 'wallet', paymentStatus: 'success');
      final fixtures = OrderFixtures([order]);
      addTearDown(fixtures.close);
      await pumpOrders(tester, fixtures, initial: details(order));

      await tester.tap(find.text('Cancel order'));
      await tester.pumpAndSettle();
      expect(
          find.text(
              '₹160.00 will be refunded to your Rizq wallet. This cannot be undone.'),
          findsOneWidget);
      await tester.tap(find.text('Keep order'));
      await tester.pumpAndSettle();
      expect(fixtures.orders.cancelled, isEmpty);

      await tester.tap(find.text('Cancel order'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Cancel order').last);
      await orderSettle(tester);
      expect(fixtures.orders.cancelled, ['order12345678']);
      expect(fixtures.wallet.credits, [('order12345678', 160.0)]);
      expect(
          find.text(
              'Order cancelled. The refund was added to your Rizq wallet.'),
          findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('Cancel order'), findsNothing);
      expect(find.text('View support chat'), findsOneWidget);
    });

    testWidgets('a failed cancel keeps the order and shows the reason',
        (tester) async {
      final order = fixtureOrder();
      final fixtures = OrderFixtures([order]);
      fixtures.orders.cancelFailure =
          const ServerFailure('Order can no longer be cancelled');
      addTearDown(fixtures.close);
      await pumpOrders(tester, fixtures, initial: details(order));

      await tester.tap(find.text('Cancel order'));
      await tester.pumpAndSettle();
      expect(find.text('This cannot be undone.'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel order').last);
      await orderSettle(tester);
      expect(find.text('Order can no longer be cancelled'), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.text('Cancel order'), findsOneWidget);
    });

    for (final dark in [false, true]) {
      testWidgets('order screens fit 320px at 200% text, dark=$dark',
          (tester) async {
        final order = fixtureOrder(status: 'processing');
        final fixtures = OrderFixtures([order]);
        addTearDown(fixtures.close);
        await pumpOrders(tester, fixtures,
            size: const Size(320, 2400), textScale: 2, dark: dark);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await pumpOrders(tester, fixtures,
            initial: details(order),
            size: const Size(320, 4000),
            textScale: 2,
            dark: dark);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('support chat', () {
    // A blinking cursor keeps scheduling frames and would stop pumpAndSettle.
    setUp(() => EditableText.debugDeterministicCursor = true);
    tearDown(() => EditableText.debugDeterministicCursor = false);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 10, 5);
    final earlier = today.subtract(const Duration(days: 3));

    RouteSettings chatRoute(String status) =>
        RouteSettings(name: AppRoutes.chat, arguments: {
          'orderId': 'order12345678',
          'orderDisplayId': 'ORDER123',
          'deliveryPartnerName': 'RizqMart Support',
          'orderStatus': status,
        });

    testWidgets('shows day dividers, times and sends messages', (tester) async {
      final fixtures = OrderFixtures([]);
      addTearDown(fixtures.close);
      await pumpOrders(tester, fixtures,
          initial: chatRoute('confirmed'), settle: false);
      fixtures.chats.push(
          'order12345678',
          Right([
            msg('2', 'admin', 'Packed today', today),
            msg('1', 'offline', 'Where is my order?', earlier),
          ]));
      await orderSettle(tester);

      expect(find.text('Today'), findsOneWidget);
      expect(find.text(ChatDateDivider.label(earlier, now)), findsOneWidget);
      expect(semantics('Support, 10:05 AM: Packed today'), findsOneWidget);
      expect(semantics(RegExp('^You, .*Where is my order')), findsOneWidget);

      final send = find.byTooltip('Send message');
      expect(
          tester
              .widget<IconButton>(
                  find.ancestor(of: send, matching: find.byType(IconButton)))
              .onPressed,
          isNull);
      await tester.enterText(find.byType(TextField), '  Thanks  ');
      await tester.pump();
      await tester.tap(send);
      await orderSettle(tester);
      expect(fixtures.chats.sent, ['Thanks']);
      expect(find.text('Thanks'), findsNothing);
    });

    testWidgets('a failed send keeps messages and restores the text',
        (tester) async {
      final fixtures = OrderFixtures([]);
      fixtures.chats.sendFailure = const NetworkFailure('offline');
      addTearDown(fixtures.close);
      await pumpOrders(tester, fixtures,
          initial: chatRoute('confirmed'), settle: false);
      fixtures.chats
          .push('order12345678', Right([msg('1', 'admin', 'Hello', today)]));
      await orderSettle(tester);

      await tester.enterText(find.byType(TextField), 'Are you there?');
      await tester.pump();
      await tester.tap(find.byTooltip('Send message'));
      await orderSettle(tester);
      expect(
          find.text('Message not sent. Check your connection and try again.'),
          findsOneWidget);
      expect(semantics(RegExp('Hello')), findsOneWidget);
      expect(find.text('Are you there?'), findsOneWidget);
    });

    testWidgets('cancelled orders close the chat; signed-out users see why',
        (tester) async {
      final fixtures = OrderFixtures([]);
      addTearDown(fixtures.close);
      await pumpOrders(tester, fixtures,
          initial: chatRoute('cancelled'), settle: false);
      fixtures.chats.push('order12345678', const Right([]));
      await orderSettle(tester);
      expect(find.textContaining('This chat is closed'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await pumpOrders(tester, fixtures,
          initial: chatRoute('confirmed'), user: () => null);
      expect(find.text('Sign in to chat'), findsOneWidget);
    });

    test('an older chat stream stops once another chat opens', () async {
      final fixtures = OrderFixtures([]);
      addTearDown(fixtures.close);
      final bloc = fixtures.chatBloc;
      bloc.add(const LoadMessagesEvent('a'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const LoadMessagesEvent('b'));
      await Future<void>.delayed(Duration.zero);
      fixtures.chats.push('a', Right([msg('x', 'admin', 'From A', today)]));
      fixtures.chats.push('b', Right([msg('y', 'admin', 'From B', today)]));
      await Future<void>.delayed(Duration.zero);
      final state = bloc.state as ChatMessagesLoadedState;
      expect(state.messages.single.text, 'From B');
      fixtures.chats.push('a', Right([msg('z', 'admin', 'Late A', today)]));
      await Future<void>.delayed(Duration.zero);
      expect((bloc.state as ChatMessagesLoadedState).messages.single.text,
          'From B');
    });
  });
}
