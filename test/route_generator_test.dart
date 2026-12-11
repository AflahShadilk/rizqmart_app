import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/features/data/data_source/services/notification_service.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/pages/main/address/address_display_page.dart';
import 'package:rizqmart/features/presentation/pages/main/chat/chat_page.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/checkout_page.dart';
import 'package:rizqmart/features/presentation/pages/main/navbar/navigation_bar.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/view_details_page.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/routes/rout_generator.dart';
import 'package:rizqmart/features/presentation/widgets/common/not_found_page.dart';

const product = ProductEntities(
    id: 'p',
    name: 'Product',
    category: 'Produce',
    brand: 'Test',
    variantDetails: [
      {'mrp': 10}
    ]);

void main() {
  final invalid = <(String, Object?)>[
    ('/missing', null),
    (AppRoutes.navigationBar, -1),
    (AppRoutes.navigationBar, 'cart'),
    (AppRoutes.productByCategory, null),
    (AppRoutes.productByCategory, 4),
    (AppRoutes.productByCategory, ' '),
    (AppRoutes.allProduct, ['wrong']),
    (AppRoutes.productDetails, null),
    (AppRoutes.productDetails, {}),
    (AppRoutes.productDetails, {'product': product, 'variantIndex': -1}),
    (AppRoutes.productDetails, {'product': product, 'variantIndex': 1}),
    (AppRoutes.productDetails, {'product': product, 'variantIndex': '0'}),
    (AppRoutes.productDetails, {'product': 'wrong'}),
    (AppRoutes.profileDetails, null),
    (AppRoutes.editProfileDetails, 'wrong'),
    (AppRoutes.userAddress, ''),
    (AppRoutes.addAddress, null),
    (AppRoutes.selectAddress, 1),
    (AppRoutes.selectAddress, {'userId': ' '}),
    (AppRoutes.selectAddress, {'userId': 'u', 'selectedAddressId': 3}),
    (AppRoutes.editAddress, {'userId': 'u', 'address': 'wrong'}),
    (AppRoutes.paymentProcessing, {}),
    (AppRoutes.paymentProcessing, {'order': 'wrong', 'paymentMethod': 'cod'}),
    (AppRoutes.orderDetails, {}),
    (AppRoutes.orderSuccess, 'wrong'),
    (AppRoutes.chat, {}),
    (AppRoutes.chat, {'orderId': 1}),
    (
      AppRoutes.chat,
      {
        'orderId': '1',
        'orderDisplayId': '1',
        'deliveryPartnerName': 'Test',
        'sellerId': 42
      }
    ),
  ];
  for (var i = 0; i < invalid.length; i++) {
    final (name, args) = invalid[i];
    testWidgets('invalid route $i ($name) returns a named not-found page',
        (tester) async {
      await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
        final settings = RouteSettings(name: name, arguments: args);
        final route = RouteGenerator.onGenerate(settings) as MaterialPageRoute;
        expect(route.settings, same(settings));
        expect(route.builder(context), isA<NotFoundPage>());
        return const SizedBox.shrink();
      })));
    });
  }

  testWidgets('legacy root aliases select the intended shell destination',
      (tester) async {
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      final expected = {
        AppRoutes.navigationBar: 0,
        AppRoutes.dashBoard: 0,
        AppRoutes.explore: 1,
        AppRoutes.cookTonight: 2,
        AppRoutes.cart: 3,
        AppRoutes.profile: 4
      };
      for (final entry in expected.entries) {
        final route = RouteGenerator.onGenerate(RouteSettings(name: entry.key))
            as MaterialPageRoute;
        final page = route.builder(context) as NavigationBarPage;
        expect(page.initialIndex, entry.value);
        expect(route.settings.name, entry.key);
      }
      return const SizedBox.shrink();
    })));
  });

  testWidgets(
      'product route accepts existing product/cart interfaces and defaults variant zero',
      (tester) async {
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      final cart = CartEntities(
          id: 'c',
          name: 'Cart',
          brand: 'Test',
          description: null,
          variantDetails: const [
            {'mrp': 10}
          ],
          count: 1,
          variantIndex: 0,
          userId: 'u');
      for (final value in [product, cart]) {
        final route = RouteGenerator.onGenerate(RouteSettings(
            name: AppRoutes.productDetails,
            arguments: {'product': value})) as MaterialPageRoute;
        final page = route.builder(context) as ProductDetailsPage;
        expect(page.product, same(value));
        expect(page.variantIndex, 0);
      }
      return const SizedBox.shrink();
    })));
  });

  test(
      'initial route creates one route rather than a hidden shell under splash',
      () {
    final routes = RouteGenerator.initialRoutes(AppRoutes.splash);
    expect(routes, hasLength(1));
    expect(routes.single.settings.name, AppRoutes.splash);
  });

  testWidgets(
      'short notification IDs and optional metadata produce a valid chat route',
      (tester) async {
    final args =
        chatArgumentsFromNotification({'orderId': 'abc', 'sellerId': 42});
    expect(args?['orderDisplayId'], 'abc');
    expect(args?['sellerId'], isNull);
    expect(chatArgumentsFromNotification({'orderId': 42}), isNull);
    expect(chatArgumentsFromNotification({'chatId': 'alone'}), isNull);
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      final route = RouteGenerator.onGenerate(
              RouteSettings(name: AppRoutes.chat, arguments: args))
          as MaterialPageRoute;
      final page = route.builder(context) as ChatPage;
      expect(page.orderId, 'abc');
      expect(page.orderStatus, 'active');
      return const SizedBox.shrink();
    })));
  });

  testWidgets('checkout and address selection routes build their pages',
      (tester) async {
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      Widget build(String name, Object? args) =>
          (RouteGenerator.onGenerate(RouteSettings(name: name, arguments: args))
                  as MaterialPageRoute)
              .builder(context);
      expect(build(AppRoutes.checkout, null), isA<CheckoutPage>());
      final legacy = build(AppRoutes.selectAddress, 'u') as AddressDisplayPage;
      expect(legacy.isSelecting, isTrue);
      expect(legacy.initialSelectedId, isNull);
      final chosen = build(AppRoutes.selectAddress,
          {'userId': 'u', 'selectedAddressId': 'work'}) as AddressDisplayPage;
      expect(chosen.userId, 'u');
      expect(chosen.initialSelectedId, 'work');
      final list = build(AppRoutes.userAddress, 'u') as AddressDisplayPage;
      expect(list.isSelecting, isFalse);
      return const SizedBox.shrink();
    })));
  });
}
