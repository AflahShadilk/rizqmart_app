import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/chat_entity.dart';
import 'package:rizqmart/features/domain/entities/main/message_entity.dart';
import 'package:rizqmart/features/domain/entities/main/order_entities.dart';
import 'package:rizqmart/features/domain/entities/main/wallet_transaction_entity.dart';
import 'package:rizqmart/features/domain/repositories/main/chat_repository.dart';
import 'package:rizqmart/features/domain/repositories/main/order_repository.dart';
import 'package:rizqmart/features/domain/repositories/main/wallet_repository.dart';
import 'package:rizqmart/features/domain/usecase/main/chat/get_messages_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/chat/initiate_chat_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/chat/send_message_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/order/cancel_order_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/order/get_user_orders_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/order/place_order_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/review/add_review_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/review/check_purchase_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/review/get_reviews_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/review/get_user_review_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/main/chat/chat_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/order/order_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/review/review_bloc.dart';
import 'package:rizqmart/features/presentation/pages/main/chat/chat_page.dart';
import 'package:rizqmart/features/presentation/pages/main/order/order_details_page.dart';
import 'package:rizqmart/features/presentation/pages/main/order/orders_page.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'product_test_app.dart';

OrderEntities fixtureOrder({
  String id = 'order12345678',
  String status = 'confirmed',
  String method = 'cod',
  String? paymentStatus = 'pending',
  double total = 160,
  DateTime? createdAt,
}) =>
    OrderEntities(
      orderId: id,
      userId: 'offline',
      items: const [
        CartEntities(
            id: 'rice',
            name: 'Offline rice',
            brand: 'Fixture',
            description: null,
            variantDetails: [
              {'unitName': '1', 'unitType': 'kg', 'mrp': 100, 'quantity': 3}
            ],
            count: 2,
            variantIndex: 0,
            userId: 'offline',
            priceAtPurchase: 90),
      ],
      subtotal: 180,
      deliveryFee: 0,
      discount: 40,
      totalCost: total,
      deliveryMethod: 'Standard delivery',
      paymentMethod: method,
      status: status,
      paymentStatus: paymentStatus,
      createdAt: createdAt ?? DateTime(2026, 12, 10, 9, 30),
      deliveryAddress: 'Fixture House, Offline Street',
      couponName: 'OFFLINE20',
      discountAmount: 20,
    );

class OrderFixtureRepository implements OrderRepository {
  List<OrderEntities> orders;
  Failure? loadFailure;
  Failure? cancelFailure;
  final cancelled = <String>[];
  OrderFixtureRepository(this.orders);

  @override
  Future<Either<Failure, List<OrderEntities>>> getUserOrders() async =>
      loadFailure != null ? Left(loadFailure!) : Right(List.of(orders));

  @override
  Future<Either<Failure, OrderEntities>> getOrderById(String orderId) async {
    final order = orders.where((o) => o.orderId == orderId).firstOrNull;
    return order == null
        ? const Left(ServerFailure('Order not found'))
        : Right(order);
  }

  @override
  Future<Either<Failure, void>> cancelOrder(String orderId) async {
    if (cancelFailure != null) return Left(cancelFailure!);
    cancelled.add(orderId);
    orders = [
      for (final o in orders)
        o.orderId == orderId ? o.copyWith(status: 'cancelled') : o
    ];
    return const Right(null);
  }

  @override
  Future<Either<Failure, String>> placeOrder(OrderEntities order) async =>
      throw UnimplementedError();
}

class RefundWalletRepository implements WalletRepository {
  final credits = <(String, double)>[];
  Failure? creditFailure;

  @override
  Future<Either<Failure, WalletTransactionEntity>> creditWallet(
      {required String userId,
      required double amount,
      required String description,
      required String referenceId,
      required TransactionType type}) async {
    if (creditFailure != null) return Left(creditFailure!);
    credits.add((referenceId, amount));
    return Right(WalletTransactionEntity(
        id: 'refund',
        walletId: userId,
        amount: amount,
        type: type,
        status: TransactionStatus.completed,
        description: description,
        timestamp: DateTime(2026)));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class ChatFixtureRepository implements ChatRepository {
  final streams =
      <String, StreamController<Either<Failure, List<MessageEntity>>>>{};
  final sent = <String>[];
  Failure? sendFailure;

  final _latest = <String, Either<Failure, List<MessageEntity>>>{};

  StreamController<Either<Failure, List<MessageEntity>>> _chat(String id) =>
      streams.putIfAbsent(id, StreamController.broadcast);

  /// Publishes a snapshot; late listeners receive the latest one first,
  /// like a Firestore query.
  void push(String id, Either<Failure, List<MessageEntity>> snapshot) {
    _latest[id] = snapshot;
    _chat(id).add(snapshot);
  }

  @override
  Future<Either<Failure, String>> createChatRoom(
          {required String orderId,
          required String userId,
          String adminId = 'admin',
          String? productId,
          String? productName,
          String? productImage,
          String? userFcmToken}) async =>
      Right(orderId);

  @override
  Stream<Either<Failure, List<MessageEntity>>> getMessages(String chatId) =>
      Stream.multi((listener) {
        final latest = _latest[chatId];
        if (latest != null) listener.add(latest);
        final subscription = _chat(chatId).stream.listen(listener.add,
            onError: listener.addError, onDone: listener.close);
        listener.onCancel = subscription.cancel;
      });

  @override
  Future<Either<Failure, void>> sendMessage(
      {required String chatId,
      required String senderId,
      required String text,
      required String senderRole}) async {
    if (sendFailure != null) return Left(sendFailure!);
    sent.add(text);
    return const Right(null);
  }

  @override
  Stream<Either<Failure, List<ChatEntity>>> getUserChats(String userId) =>
      const Stream.empty();

  @override
  Stream<Either<Failure, List<ChatEntity>>> getAdminChats(String adminId) =>
      const Stream.empty();

  Future<void> close() =>
      Future.wait(streams.values.map((controller) => controller.close()));
}

class OrderFixtures {
  final OrderFixtureRepository orders;
  final wallet = RefundWalletRepository();
  final chats = ChatFixtureRepository();
  final reviews = ReviewFixtureRepository();
  OrderFixtures(List<OrderEntities> orders)
      : orders = OrderFixtureRepository(orders);

  late final orderBloc = OrderBloc(
      placeOrderUsecase: PlaceOrderUsecase(orders),
      getUserOrdersUsecase: GetUserOrdersUsecase(orders),
      cancelOrderUsecase: CancelOrderUsecase(orders, wallet));
  late final chatBloc = ChatBloc(
      createChatRoomUseCase: CreateChatRoomUseCase(chats),
      getMessagesUseCase: GetMessagesUseCase(chats),
      sendMessageUseCase: SendMessageUseCase(chats),
      deviceToken: () async => null);
  late final reviewBloc = ReviewBloc(
      addReviewUseCase: AddReviewUseCase(repository: reviews),
      getReviewsUseCase: GetReviewsUseCase(repository: reviews),
      checkPurchaseUseCase: CheckPurchaseUseCase(repository: reviews),
      getUserReviewUseCase: GetUserReviewUseCase(repository: reviews));

  /// ChatBloc.close() does not complete while a message listener started by
  /// a nested event is open (the app keeps one ChatBloc for its lifetime), so
  /// it is closed without waiting.
  Future<void> close() async {
    unawaited(chatBloc.close());
    unawaited(chats.close());
    await Future.wait([orderBloc.close(), reviewBloc.close()]);
  }
}

class OrderTestApp extends StatelessWidget {
  final OrderFixtures fixtures;
  final RouteSettings initial;
  final bool dark;
  final double textScale;
  final String? Function()? currentUserId;
  const OrderTestApp(
      {super.key,
      required this.fixtures,
      this.initial = const RouteSettings(name: AppRoutes.orders),
      this.dark = false,
      this.textScale = 1,
      this.currentUserId});

  Route<dynamic> _route(RouteSettings settings) => MaterialPageRoute(
      settings: settings,
      builder: (context) {
        switch (settings.name) {
          case AppRoutes.orders:
            return const OrdersPage();
          case AppRoutes.orderDetails:
            return OrderDetailsPage(order: settings.arguments as OrderEntities);
          case AppRoutes.chat:
            final args = settings.arguments as Map;
            return ChatPage(
              orderId: args['orderId'] as String,
              orderDisplayId: args['orderDisplayId'] as String,
              deliveryPartnerName: args['deliveryPartnerName'] as String,
              orderStatus: args['orderStatus'] as String? ?? 'active',
              currentUserId: currentUserId ?? () => 'offline',
            );
        }
        return Scaffold(appBar: AppBar(title: Text('Route ${settings.name}')));
      });

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: fixtures.orderBloc),
          BlocProvider.value(value: fixtures.chatBloc),
          BlocProvider.value(value: fixtures.reviewBloc),
        ],
        child: MaterialApp(
          theme: dark ? AppTheme.dark : AppTheme.light,
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!),
          onGenerateInitialRoutes: (_) => [
            _route(const RouteSettings(name: '/root')),
            _route(initial),
          ],
          onGenerateRoute: _route,
        ),
      );
}

Future<void> orderSettle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}
