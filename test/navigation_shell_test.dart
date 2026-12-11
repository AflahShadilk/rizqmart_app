import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/search_bar/search_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/search_bar/search_state.dart';
import 'package:rizqmart/features/presentation/pages/main/navbar/navigation_bar.dart';
import 'package:rizqmart/features/presentation/pages/main/navbar/widgets/bottom_navigation_bar_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'helpers/navigation_test_app.dart';

const item = CartEntities(
    id: 'test',
    name: 'Test',
    brand: 'Test',
    description: null,
    variantDetails: [
      {'mrp': 10}
    ],
    count: 3,
    variantIndex: 0,
    userId: 'offline');

void main() {
  late NavigationCubit navigation;
  late TestCartBloc cart;
  setUp(() {
    navigation = NavigationCubit();
    cart = TestCartBloc();
  });
  tearDown(() async {
    await navigation.close();
    await cart.close();
  });

  test('navigation index accepts exactly five tabs', () {
    for (var index = 0; index < 5; index++) {
      navigation.updateIndex(index);
      expect(navigation.currentIndex, index);
    }
    navigation.updateIndex(-1);
    navigation.updateIndex(5);
    expect(navigation.state, 4);
  });

  testWidgets('five lazy tabs retain counter, search state and scroll',
      (tester) async {
    await tester
        .pumpWidget(NavigationTestApp(navigation: navigation, cart: cart));
    await tester.pumpAndSettle();
    expect(find.byType(ProbeTab, skipOffstage: false), findsOneWidget);
    await tester.tap(find.text('Count 0'));
    await tester.enterText(find.byKey(const ValueKey('search-0')), 'app');
    final homeState = tester.state<ProbeTabState>(find.byType(ProbeTab));
    homeState.scroll.jumpTo(500);
    final homeSearch =
        tester.element(find.byType(ProbeTab)).read<SearchCubit>();
    await tester.tap(find.byTooltip('Explore'));
    await tester.pumpAndSettle();
    final exploreSearch =
        tester.element(find.byType(ProbeTab)).read<SearchCubit>();
    expect(exploreSearch, isNot(same(homeSearch)));
    await tester.enterText(find.byKey(const ValueKey('search-1')), 'pear');
    for (final label in ['Rizq AI', 'Cart, 0 items', 'Account', 'Home']) {
      await tester.tap(find.byTooltip(label));
      await tester.pumpAndSettle();
    }
    expect(find.byType(ProbeTab, skipOffstage: false), findsNWidgets(5));
    expect(find.text('Count 1'), findsOneWidget);
    expect(homeState.search.text, 'app');
    expect(homeState.scroll.offset, 500);
    expect((homeSearch.state as SearchReasultState).filteredItems, ['apple']);
    expect((exploreSearch.state as SearchReasultState).filteredItems, ['pear']);
    expect(cart.events.whereType<GetCartItemsEvent>(), hasLength(1));
  });

  testWidgets('cart badge uses quantity, survives transient states, and clears',
      (tester) async {
    await tester
        .pumpWidget(NavigationTestApp(navigation: navigation, cart: cart));
    cart.send(CartLoadedState.fromItems([item, item]));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cart, 6 items'), findsOneWidget);
    cart.send(const CartLoadingState());
    await tester.pump();
    cart.send(const CartErrorState(message: 'offline'));
    await tester.pump();
    expect(find.byTooltip('Cart, 6 items'), findsOneWidget);
    await tester.tap(find.byTooltip('Account'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cart, 6 items'), findsOneWidget);
    cart.send(const CartEmptyState());
    await tester.pumpAndSettle();
    expect(find.byTooltip('Cart, 0 items'), findsOneWidget);
  });

  testWidgets('details hide the shell bar, pop first, then Back returns Home',
      (tester) async {
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(NavigationTestApp(
        navigation: navigation, cart: cart, navigatorKey: key));
    await tester.tap(find.byTooltip('Explore'));
    await tester.pumpAndSettle();
    for (final flow in ['product', 'payment', 'chat']) {
      await tester.tap(find.text('Open $flow'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomNavigationBarWidget), findsNothing);
      expect(find.text('/probe/$flow'), findsOneWidget);
      await key.currentState!.maybePop();
      await tester.pumpAndSettle();
      expect(navigation.state, NavigationCubit.explore);
      expect(find.byType(BottomNavigationBarWidget), findsOneWidget);
    }
    await key.currentState!.maybePop();
    await tester.pumpAndSettle();
    expect(navigation.state, NavigationCubit.home);
    expect(await key.currentState!.maybePop(), isFalse);
  });

  testWidgets(
      'root shortcuts reuse the shell and sign-in clears the old session',
      (tester) async {
    await tester
        .pumpWidget(NavigationTestApp(navigation: navigation, cart: cart));
    await tester.tap(find.text('Open product'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go to cart tab'));
    await tester.pumpAndSettle();
    expect(navigation.state, NavigationCubit.cart);
    expect(find.byType(NavigationBarPage, skipOffstage: false), findsOneWidget);
    await tester.tap(find.text('Test sign out'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBarPage, skipOffstage: false), findsNothing);
    expect(cart.events.whereType<ResetCartSessionEvent>(), hasLength(1));
    await tester.tap(find.text('Test sign in'));
    await tester.pumpAndSettle();
    expect(navigation.state, NavigationCubit.home);
    expect(cart.events.whereType<GetCartItemsEvent>(), hasLength(2));
    expect(find.text('Count 0'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('responsive navigation fits 320px at 200% text, dark=$dark',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 740);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(NavigationTestApp(
          navigation: navigation,
          cart: cart,
          dark: dark,
          textScale: 2,
          tabBuilder: (_, index) => Center(child: Text('Root $index'))));
      await tester.pumpAndSettle();
      for (final label in [
        'Home',
        'Explore',
        'Rizq AI',
        'Cart, 0 items',
        'Account'
      ]) {
        await tester.tap(find.byTooltip(label));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
      final semantics = tester.ensureSemantics();
      expect(find.bySemanticsLabel('Cart, 0 items'), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('desktop rail and narrow bar preserve the same root instance',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1100, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester
        .pumpWidget(NavigationTestApp(navigation: navigation, cart: cart));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    await tester.tap(find.text('Count 0'));
    final state = tester.state<ProbeTabState>(find.byType(ProbeTab));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 740);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsNothing);
    expect(tester.state<ProbeTabState>(find.byType(ProbeTab)), same(state));
    expect(find.text('Count 1'), findsOneWidget);
  });
}
