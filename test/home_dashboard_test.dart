import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/features/data/model/main/notification_model.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_state.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_state.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/product_card.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/widgets/notification_dropdown.dart';
import 'package:rizqmart/features/presentation/pages/main/navbar/widgets/bottom_navigation_bar_widget.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'helpers/home_test_app.dart';

/// Home builds product rows lazily, so scroll until [finder] is built.
Future<void> homeReveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) return;
  tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position
      .jumpTo(0);
  await tester.pumpAndSettle();
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 300,
        scrollable: find.byType(Scrollable).first);
  }
}

Future<void> homeTap(WidgetTester tester, Finder finder) async {
  await homeReveal(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}

Finder riceCard() => find.byWidgetPredicate(
    (widget) => widget is ProductCard && widget.product.id == 'rice');
Finder riceControl(String tooltip) =>
    find.descendant(of: riceCard(), matching: find.byTooltip(tooltip));

void main() {
  late HomeFixtures fixtures;
  void homeTestWidgets(String description, WidgetTesterCallback callback) {
    testWidgets(description, (tester) async {
      // Tall enough that Home's lazily built product rows are on screen.
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      fixtures = HomeFixtures();
      await callback(tester);
    });
  }

  tearDown(() async {
    await fixtures.close();
  });

  homeTestWidgets(
      'Home loads real dependencies once without requesting GPS and links categories/details',
      (tester) async {
    final visited = <RouteSettings>[];
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
        HomeTestApp(fixtures: fixtures, visited: visited, navigatorKey: key));
    await tester.pumpAndSettle();
    expect(
        fixtures.address.events.whereType<LoadAddressesEvent>(), hasLength(1));
    expect(
        fixtures.address.events.whereType<GetCurrentLocationEvent>(), isEmpty);
    expect(fixtures.catalogRepository.subscriptions, 1);
    expect(fixtures.wishlistRepository.subscriptions, 1);
    expect(fixtures.notificationRepository.requestedUsers, ['offline']);
    await homeTap(tester, find.text('Pantry'));
    expect(visited.last.name, AppRoutes.productByCategory);
    expect(visited.last.arguments, 'Pantry');
    key.currentState!.pop();
    await tester.pumpAndSettle();
    await homeTap(tester, find.text('Offline rice'));
    expect(visited.last.name, AppRoutes.productDetails);
    expect((visited.last.arguments as Map)['product'], same(homeProduct));
    expect(find.byType(BottomNavigationBarWidget), findsNothing);
  });

  homeTestWidgets(
      'trimmed search survives tabs and new catalog snapshots, and clear restores Home',
      (tester) async {
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' pantry ');
    await tester.pumpAndSettle();
    expect(find.text('Search results (1)'), findsOneWidget);
    expect(find.text('Offline apples'), findsNothing);
    await homeTap(tester, find.byTooltip('Explore'));
    await homeTap(tester, find.byTooltip('Home'));
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        ' pantry ');
    fixtures.catalogRepository.publish([
      homeProduct,
      const ProductEntities(
          id: 'beans',
          name: 'Offline beans',
          category: 'Pantry',
          brand: 'Fixture',
          variantDetails: [
            {'mrp': 50, 'quantity': 4}
          ])
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Search results (2)'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'no match');
    await tester.pumpAndSettle();
    expect(find.text('No matching products'), findsOneWidget);
    await homeTap(tester, find.byTooltip('Clear search'));
    expect(find.text('Your everyday shop'), findsOneWidget);
    expect(fixtures.catalogRepository.subscriptions, 1);
  });

  homeTestWidgets(
      'cart add is confirmed once, quantities respect stock and decrement removes one',
      (tester) async {
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures));
    await tester.pumpAndSettle();
    final add = find.descendant(of: riceCard(), matching: find.text('Add'));
    await tester.ensureVisible(add);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(
        fixtures.cartRepository.actions.where((action) => action == 'add:rice'),
        hasLength(1));
    expect((fixtures.cart.state as CartLoadedState).items.single.count, 1);
    expect(find.byTooltip('Cart, 1 items'), findsOneWidget);
    await homeTap(tester, riceControl('Increase quantity'));
    await homeTap(tester, riceControl('Increase quantity'));
    expect(fixtures.cartRepository.items.single.count, 3);
    expect(
        tester
            .widget<IconButton>(find.descendant(
                of: riceCard(),
                matching: find.byWidgetPredicate((widget) =>
                    widget is IconButton &&
                    widget.tooltip == 'Increase quantity')))
            .onPressed,
        isNull);
    await homeTap(tester, riceControl('Decrease quantity'));
    await homeTap(tester, riceControl('Decrease quantity'));
    await homeTap(tester, riceControl('Remove from cart'));
    expect(fixtures.cartRepository.items, isEmpty);
    expect(find.byTooltip('Cart, 0 items'), findsOneWidget);
  });

  homeTestWidgets(
      'cart failure never shows a false success and wishlist stays synchronized across a route',
      (tester) async {
    fixtures.cartRepository.failWrites = true;
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures, navigatorKey: key));
    await tester.pumpAndSettle();
    await homeTap(
        tester, find.descendant(of: riceCard(), matching: find.text('Add')));
    expect(fixtures.cartRepository.items, isEmpty);
    expect(find.textContaining('Offline cart update failed'), findsOneWidget);
    expect(find.textContaining('added to cart!'), findsNothing);
    await homeTap(
        tester,
        find.descendant(
            of: riceCard(),
            matching: find.byWidgetPredicate((widget) =>
                widget is IconButton &&
                widget.tooltip == 'Save Offline rice to wishlist')));
    expect(fixtures.wishlistRepository.items.single.id, 'rice_variant_0');
    expect(riceControl('Remove Offline rice from wishlist'), findsOneWidget);
    await homeTap(tester, find.byTooltip('Wishlist'));
    expect(find.text('Offline rice - 1'), findsOneWidget);
    key.currentState!.pop();
    await tester.pumpAndSettle();
    await homeTap(tester, riceControl('Remove Offline rice from wishlist'));
    expect(fixtures.wishlistRepository.items, isEmpty);
  });

  homeTestWidgets(
      'same-id product changes refresh price/stock and malformed variants stay safe',
      (tester) async {
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures));
    await tester.pumpAndSettle();
    expect(find.descendant(of: riceCard(), matching: find.text('₹90.00')),
        findsOneWidget);
    fixtures.catalogRepository.publish([
      const ProductEntities(
          id: 'rice',
          name: 'Offline rice',
          category: 'Pantry',
          brand: 'Fixture',
          variantDetails: [
            {'mrp': 60, 'quantity': 0}
          ]),
      const ProductEntities(
          id: 'broken',
          name: 'No options',
          category: '',
          brand: '',
          variantDetails: [])
    ]);
    await tester.pumpAndSettle();
    expect(find.descendant(of: riceCard(), matching: find.text('₹60.00')),
        findsOneWidget);
    expect(find.descendant(of: riceCard(), matching: find.text('Out of stock')),
        findsOneWidget);
    expect(find.text('Price unavailable'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  homeTestWidgets('empty and failed catalogs have working recovery',
      (tester) async {
    fixtures.catalogRepository.failure = const NetworkFailure();
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures));
    await tester.pumpAndSettle();
    expect(find.text('Unable to load groceries'), findsOneWidget);
    fixtures.catalogRepository.failure = null;
    fixtures.catalogRepository.products = [];
    await homeTap(tester, find.text('Retry products'));
    expect(find.text('No products yet'), findsOneWidget);
    fixtures.catalogRepository.publish([homeProduct]);
    await tester.pumpAndSettle();
    expect(find.text('Offline rice'), findsOneWidget);
  });

  homeTestWidgets('address selection is explicit and updates the Home label',
      (tester) async {
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures));
    await tester.pumpAndSettle();
    await homeTap(tester, find.textContaining('Home · Test street'));
    await homeTap(tester, find.text('Choose a saved address'));
    await homeTap(tester, find.text('Select fixture Work address'));
    expect(find.textContaining('Work · Other street'), findsOneWidget);
    expect(
        fixtures.address.events.whereType<GetCurrentLocationEvent>(), isEmpty);
    await homeTap(tester, find.textContaining('Work · Other street'));
    await homeTap(tester, find.text('Use current location'));
    expect(fixtures.address.events.whereType<GetCurrentLocationEvent>(),
        hasLength(1));
    expect(find.text('Offline current location'), findsOneWidget);
  });

  homeTestWidgets(
      'coupon details browse supported products and expired offers are omitted',
      (tester) async {
    fixtures.couponRepository.coupons = [
      homeCoupon(),
      homeCoupon(id: 'expired', expiry: DateTime(2020)),
      homeCoupon(id: 'inactive', active: false)
    ];
    final visited = <RouteSettings>[];
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures, visited: visited));
    await tester.pumpAndSettle();
    expect(find.text('OFFLINE10'), findsOneWidget);
    await homeTap(tester, find.text('View offer details'));
    expect(
        find.text('Final eligibility is checked at checkout.'), findsOneWidget);
    await homeTap(tester, find.text('Browse eligible products'));
    expect(visited.last.name, AppRoutes.allProduct);
    expect((visited.last.arguments as List<ProductEntities>).map((p) => p.id),
        ['rice']);
  });

  homeTestWidgets('See all uses a responsive scrolling product grid',
      (tester) async {
    fixtures.catalogRepository.products = List.generate(
        12,
        (i) => ProductEntities(
                id: 'p$i',
                name: 'Catalog $i',
                category: 'Pantry',
                brand: 'Fixture',
                variantDetails: const [
                  {'mrp': 10, 'quantity': 2}
                ]));
    final visited = <RouteSettings>[];
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures, visited: visited));
    await tester.pumpAndSettle();
    // Home now lists the whole catalogue lazily; See all keeps its own page.
    expect(find.byType(ProductCard), findsWidgets);
    await homeTap(tester, find.text('See all'));
    expect((visited.last.arguments as List).length, 12);
    await tester.scrollUntilVisible(find.text('Catalog 11'), 400,
        scrollable: find.byType(Scrollable).last);
    expect(find.text('Catalog 11'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  homeTestWidgets('See all reports cart errors on the active route',
      (tester) async {
    fixtures.cartRepository.failWrites = true;
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures));
    await tester.pumpAndSettle();
    await homeTap(tester, find.text('See all'));
    await homeTap(
        tester, find.descendant(of: riceCard(), matching: find.text('Add')));
    expect(find.textContaining('Offline cart update failed'), findsOneWidget);
    expect(fixtures.cartRepository.items, isEmpty);
  });

  homeTestWidgets(
      'notification preview can dismiss and routes View all without the shell bar',
      (tester) async {
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures));
    await tester.pumpAndSettle();
    await homeTap(tester, find.byTooltip('Notifications, 1 unread'));
    expect(find.byType(NotificationDropdown), findsOneWidget);
    await homeTap(tester, find.byTooltip('Close notifications'));
    expect(find.byType(NotificationDropdown), findsNothing);
    await homeTap(tester, find.byTooltip('Notifications, 1 unread'));
    await homeTap(tester, find.text('View all notifications'));
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.byType(BottomNavigationBarWidget), findsNothing);
  });

  homeTestWidgets(
      'notification actions mark read and require confirmation before clearing',
      (tester) async {
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures, navigatorKey: key));
    await tester.pumpAndSettle();
    key.currentState!.pushNamed(AppRoutes.notifications);
    await tester.pumpAndSettle();
    await homeTap(tester, find.byTooltip('Notification actions'));
    await homeTap(tester, find.text('Mark all as read'));
    expect(
        (fixtures.notifications.state as NotificationLoadedState).unreadCount,
        0);
    await homeTap(tester, find.byTooltip('Notification actions'));
    await homeTap(tester, find.text('Clear all'));
    await homeTap(tester, find.text('Cancel'));
    expect(fixtures.notificationRepository.items, hasLength(1));
    await homeTap(tester, find.byTooltip('Notification actions'));
    await homeTap(tester, find.text('Clear all'));
    await homeTap(tester, find.text('Clear all'));
    expect(fixtures.notificationRepository.items, isEmpty);
    expect(find.text('No notifications'), findsOneWidget);
  });

  homeTestWidgets('notifications group by day and swipe marks one read',
      (tester) async {
    fixtures.notificationRepository.items = [
      NotificationModel(
          id: 'fresh',
          title: 'Fresh update',
          body: 'Arrived today.',
          timestamp: DateTime.now(),
          isRead: false,
          type: 'general'),
      homeNotification(id: 'old', read: true),
    ];
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures, navigatorKey: key));
    await tester.pumpAndSettle();
    key.currentState!.pushNamed(AppRoutes.notifications);
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Earlier'), findsOneWidget);
    final semantics = tester.ensureSemantics();
    expect(
        find.bySemanticsLabel(RegExp('Unread, Fresh update')), findsOneWidget);
    semantics.dispose();
    await tester.drag(find.text('Fresh update'), const Offset(500, 0));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(
        (fixtures.notifications.state as NotificationLoadedState).unreadCount,
        0);
    expect(find.text('Fresh update'), findsOneWidget);
  });

  homeTestWidgets('notification failure keeps updates readable and can retry',
      (tester) async {
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures, navigatorKey: key));
    await tester.pumpAndSettle();
    key.currentState!.pushNamed(AppRoutes.notifications);
    await tester.pumpAndSettle();
    fixtures.notificationRepository.updates.addError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(find.text('Offline update notice'), findsOneWidget);
    await homeTap(tester, find.text('Retry notifications'));
    expect((fixtures.notifications.state as NotificationLoadedState).message,
        isNull);
    expect(
        fixtures.notificationRepository.requestedUsers, ['offline', 'offline']);
  });

  for (final type in ['order', 'chat', 'general']) {
    homeTestWidgets(
        'notification $type marks read and safely opens its destination',
        (tester) async {
      fixtures.notificationRepository.items = [
        homeNotification(
            type: type,
            data: type == 'chat'
                ? {'orderId': 'x', 'deliveryPartnerName': 42}
                : null)
      ];
      final key = GlobalKey<NavigatorState>();
      final visited = <RouteSettings>[];
      await tester.pumpWidget(
          HomeTestApp(fixtures: fixtures, navigatorKey: key, visited: visited));
      await tester.pumpAndSettle();
      key.currentState!.pushNamed(AppRoutes.notifications);
      await tester.pumpAndSettle();
      await homeTap(tester, find.text('Offline update notice'));
      expect(fixtures.notificationRepository.items.single.isRead, isTrue);
      expect(
          visited.last.name,
          type == 'order'
              ? AppRoutes.orders
              : type == 'chat'
                  ? AppRoutes.chat
                  : AppRoutes.notifications);
      expect(tester.takeException(), isNull);
    });
  }

  for (final dark in [false, true]) {
    homeTestWidgets(
        'Home and notification preview fit 320px, 200% text, dark=$dark',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      tester.view.viewInsets = const FakeViewPadding(bottom: 200);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(
          HomeTestApp(fixtures: fixtures, dark: dark, textScale: 2));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Offline rice'), 250,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester.view.viewInsets = const FakeViewPadding();
      await tester.pumpAndSettle();
      await homeTap(tester, find.byTooltip('Notifications, 1 unread'));
      expect(find.text('View all notifications'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  homeTestWidgets(
      'refresh completes from the real catalog result and session disposal cancels streams',
      (tester) async {
    await tester.pumpWidget(HomeTestApp(fixtures: fixtures));
    await tester.pumpAndSettle();
    final indicator =
        tester.state<RefreshIndicatorState>(find.byType(RefreshIndicator));
    final refresh = indicator.show();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    await refresh;
    expect(fixtures.catalog.state, isA<LoadedProductState>());
    expect(fixtures.catalogRepository.subscriptions, 2);
    expect(fixtures.catalogRepository.cancellations, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(fixtures.catalogRepository.cancellations, 2);
    expect(fixtures.wishlistRepository.cancellations, 1);
    expect(fixtures.notificationRepository.cancellations, 2);
    expect(fixtures.cartRepository.actions.where((action) => action == 'clear'),
        isEmpty);
  });
}
