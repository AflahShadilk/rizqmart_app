import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/presentation/cubits/product_layout/product_layout_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_state.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/widgets/product_sort_row.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/product_card.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers/home_test_app.dart';

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}

void main() {
  group('ProductLayoutCubit', () {
    test('saves the list choice and restores it on the next launch', () async {
      SharedPreferences.setMockInitialValues({});
      final first = ProductLayoutCubit();
      await first.select(ProductLayout.list);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(ProductLayoutCubit.prefsKey), isTrue);
      await first.close();
      final next = ProductLayoutCubit();
      expect(next.state, ProductLayout.grid);
      await next.restore();
      expect(next.state, ProductLayout.list);
      await next.close();
    });

    test('a choice made before restore finishes wins', () async {
      SharedPreferences.setMockInitialValues(
          {ProductLayoutCubit.prefsKey: true});
      final cubit = ProductLayoutCubit();
      await cubit.select(ProductLayout.grid);
      await cubit.restore();
      expect(cubit.state, ProductLayout.grid);
      await cubit.close();
    });
  });

  group('sortProducts', () {
    const unpriced = ProductEntities(
        id: 'none',
        name: 'No price',
        category: 'Pantry',
        brand: '',
        variantDetails: [{}]);
    const rated = ProductEntities(
        id: 'rated',
        name: 'Rated',
        category: 'Pantry',
        brand: '',
        rating: 4.5,
        reviewCount: 3,
        variantDetails: [
          {'mrp': 120, 'quantity': 4}
        ]);
    const products = [homeProduct, unpriced, fruitProduct, rated];
    List<String> ids(ProductSort sort) =>
        [for (final p in sortProducts(products, sort)) p.id];

    test('orders by real price, discount and rating; no price goes last', () {
      expect(ids(ProductSort.featured), ['rice', 'none', 'apple', 'rated']);
      expect(
          ids(ProductSort.priceLowToHigh), ['apple', 'rice', 'rated', 'none']);
      expect(
          ids(ProductSort.priceHighToLow), ['rated', 'rice', 'apple', 'none']);
      expect(ids(ProductSort.discount).first, 'rice');
      expect(ids(ProductSort.rating).first, 'rated');
    });
  });

  group('Home product views', () {
    late HomeFixtures fixtures;
    setUp(() => fixtures = HomeFixtures());
    tearDown(() => fixtures.close());

    testWidgets('switches Home between grid and list, and See all follows',
        (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(HomeTestApp(fixtures: fixtures));
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsNWidgets(2));
      expect(find.byType(ProductListTile), findsNothing);
      await tapAndSettle(tester, find.byTooltip('List view'));
      expect(fixtures.layout.state, ProductLayout.list);
      expect(find.byType(ProductListTile), findsNWidgets(2));
      expect(find.byType(ProductCard), findsNothing);
      // List rows keep the real price, offer and stock details.
      Finder inList(String text) => find.descendant(
          of: find.byType(ProductListTile), matching: find.text(text));
      expect(inList('₹90.00'), findsOneWidget);
      expect(inList('10% off'), findsOneWidget);
      expect(inList('Out of stock'), findsOneWidget);
      await tapAndSettle(tester, find.text('See all'));
      expect(find.text('All products'), findsOneWidget);
      expect(find.byType(ProductListTile), findsNWidgets(2));
      await tapAndSettle(tester, find.byTooltip('Grid view'));
      expect(find.byType(ProductCard), findsNWidgets(2));
      List<String> order() => [
            for (final card
                in tester.widgetList<ProductCard>(find.byType(ProductCard)))
              card.product.id
          ];
      expect(order(), ['rice', 'apple']);
      await tapAndSettle(tester, find.text('Price: low to high'));
      expect(order(), ['apple', 'rice']);
      await tapAndSettle(tester, find.text('Featured'));
      expect(order(), ['rice', 'apple']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('list rows open details and add to cart', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final visited = <RouteSettings>[];
      await fixtures.layout.select(ProductLayout.list);
      await tester
          .pumpWidget(HomeTestApp(fixtures: fixtures, visited: visited));
      await tester.pumpAndSettle();
      final rice = find.byWidgetPredicate(
          (w) => w is ProductListTile && w.product.id == 'rice');
      await tapAndSettle(
          tester, find.descendant(of: rice, matching: find.text('Add')));
      expect(fixtures.cartRepository.actions, ['add:rice']);
      await tapAndSettle(tester,
          find.descendant(of: rice, matching: find.text('Offline rice')));
      expect(visited.last.name, AppRoutes.productDetails);
    });

    for (final dark in [false, true]) {
      testWidgets('list view fits 320px at 200% text, dark=$dark',
          (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 640);
        addTearDown(tester.view.reset);
        await fixtures.layout.select(ProductLayout.list);
        await tester.pumpWidget(
            HomeTestApp(fixtures: fixtures, dark: dark, textScale: 2));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.text('Offline apples'), 250,
            scrollable: find.byType(Scrollable).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('product photos decode at their drawn size', (tester) async {
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: const Center(
            child: SizedBox(
                width: 100,
                child: ProductImage(
                    imageUrl: 'https://example.com/a.jpg', height: 80)))));
    final image =
        tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
    expect(image.memCacheWidth, 300);
    expect(image.memCacheHeight, isNull);
    expect(image.fadeOutDuration, Duration.zero);
  });

  test('stock notes only show when they matter', () {
    expect(productStockNote(null), 'Availability unavailable');
    expect(productStockNote(0), 'Out of stock');
    expect(productStockNote(3), 'Only 3 left');
    expect(productStockNote(40), isNull);
  });
}
