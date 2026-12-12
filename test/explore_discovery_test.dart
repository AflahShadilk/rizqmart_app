import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/cubits/productbycategory/filter_state.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/product_card.dart';
import 'package:rizqmart/features/presentation/pages/main/explore/widgets/category_sidebar.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'helpers/explore_test_app.dart';
import 'helpers/home_test_app.dart';

List<String> shownProducts(WidgetTester tester) => tester
    .widgetList<ProductCard>(find.byType(ProductCard))
    .map((card) => card.product.id)
    .toList();

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  late HomeFixtures fixtures;
  late ExploreFixtureRepository repository;

  setUp(() {
    fixtures = HomeFixtures();
    repository = ExploreFixtureRepository();
  });

  tearDown(() async {
    await fixtures.close();
  });

  Future<void> pumpPhone(WidgetTester tester, Widget app,
      {Size size = const Size(700, 1000)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app);
    await settle(tester);
  }

  testWidgets('landing shows real categories with counts and opens a category',
      (tester) async {
    final visited = <RouteSettings>[];
    await pumpPhone(
        tester,
        ExploreTestApp(
            fixtures: fixtures, repository: repository, visited: visited));
    for (final label in [
      'Fruits, 3 products',
      'Dairy, 1 product',
      'Bakery, 0 products',
      'Snacks, 1 product'
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    await tapAndSettle(tester, find.text('Dairy'));
    expect(visited.last.name, AppRoutes.productByCategory);
    expect(visited.last.arguments, 'Dairy');
    expect(find.byType(CategorySidebar), findsOneWidget);
    expect(shownProducts(tester), ['milk']);
  });

  testWidgets('landing search is debounced and shows inline results',
      (tester) async {
    await pumpPhone(
        tester, ExploreTestApp(fixtures: fixtures, repository: repository));
    await tester.enterText(find.byType(TextField), '  orchard ');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ProductCard), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('2 results'), findsOneWidget);
    expect(shownProducts(tester), ['apple', 'mango']);
    await tester.enterText(find.byType(TextField), 'nothing here');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('No matching products'), findsOneWidget);
    await tapAndSettle(tester, find.text('Clear search'));
    expect(find.text('Shop by category'), findsOneWidget);
  });

  testWidgets('landing failure recovers with retry', (tester) async {
    repository.throwError = true;
    await pumpPhone(
        tester, ExploreTestApp(fixtures: fixtures, repository: repository));
    expect(find.text('Unable to load categories'), findsOneWidget);
    repository.throwError = false;
    await tapAndSettle(tester, find.text('Retry'));
    expect(find.text('Shop by category'), findsOneWidget);
    expect(repository.productLoads, 2);
  });

  testWidgets('sidebar switches category in place and keeps shared settings',
      (tester) async {
    final visited = <RouteSettings>[];
    await pumpPhone(
        tester,
        ExploreTestApp(
            fixtures: fixtures,
            repository: repository,
            category: 'Fruits',
            visited: visited));
    expect(shownProducts(tester), ['apple', 'banana', 'mango']);
    expect(find.text('3 products'), findsOneWidget);
    expect(tester.getSemantics(find.bySemanticsLabel('Fruits, 3 products')),
        containsSemantics(isSelected: true));

    await tapAndSettle(tester, find.byTooltip('Sort products, Featured'));
    await tapAndSettle(
        tester,
        find.byWidgetPredicate((widget) =>
            widget is CheckedPopupMenuItem<ProductSort> &&
            widget.value == ProductSort.priceHighToLow));
    expect(shownProducts(tester), ['mango', 'apple', 'banana']);

    final routes = visited.length;
    await tapAndSettle(tester, find.bySemanticsLabel('Dairy, 1 product'));
    expect(visited.length, routes);
    expect(find.widgetWithText(AppBar, 'Dairy'), findsOneWidget);
    expect(shownProducts(tester), ['milk']);
    expect(find.byTooltip('Sort products, Price: high to low'), findsOneWidget);

    await tapAndSettle(tester, find.bySemanticsLabel('Bakery, 0 products'));
    expect(find.text('No products in Bakery yet'), findsOneWidget);

    await tapAndSettle(tester, find.bySemanticsLabel('Snacks, 1 product'));
    expect(shownProducts(tester), ['chips']);
  });

  testWidgets('filters apply from the sheet, show badges and clear',
      (tester) async {
    await pumpPhone(
        tester,
        ExploreTestApp(
            fixtures: fixtures, repository: repository, category: 'Fruits'));
    await tapAndSettle(tester, find.byTooltip('Filter products'));
    expect(find.text('Brand'), findsOneWidget);
    expect(find.text('Pack size'), findsOneWidget);
    await tapAndSettle(tester, find.text('In stock only'));
    await tapAndSettle(tester, find.widgetWithText(FilterChip, 'Orchard'));
    await tapAndSettle(tester, find.text('Show results'));

    expect(shownProducts(tester), ['apple']);
    expect(find.text('1 product'), findsOneWidget);
    expect(find.byTooltip('Filter products, 2 active'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'In stock'), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Remove Orchard filter'));
    expect(shownProducts(tester), ['apple', 'banana']);

    await tapAndSettle(tester, find.byTooltip('Filter products, 1 active'));
    await tapAndSettle(tester, find.text('On offer only'));
    await tapAndSettle(tester, find.widgetWithText(FilterChip, '1 kg'));
    await tapAndSettle(tester, find.text('Show results'));
    expect(find.text('No matching products'), findsOneWidget);

    await tapAndSettle(tester, find.text('Clear filters and search'));
    expect(shownProducts(tester), ['apple', 'banana', 'mango']);
    expect(find.byTooltip('Filter products'), findsOneWidget);
  });

  testWidgets('pack-size filter opens the matching variant in details',
      (tester) async {
    await pumpPhone(
        tester,
        ExploreTestApp(
            fixtures: fixtures, repository: repository, category: 'Fruits'));
    await tapAndSettle(tester, find.byTooltip('Filter products'));
    await tapAndSettle(tester, find.widgetWithText(FilterChip, '1 kg'));
    await tapAndSettle(tester, find.text('Show results'));
    expect(find.text('1 kg'), findsNWidgets(3));
    await tapAndSettle(tester, find.text('Fixture apples'));
    expect(find.text('Fixture apples variant 1'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(shownProducts(tester), ['apple', 'mango']);
    expect(find.byTooltip('Filter products, 1 active'), findsOneWidget);
  });

  testWidgets('category search is debounced and combines with filters',
      (tester) async {
    await pumpPhone(
        tester,
        ExploreTestApp(
            fixtures: fixtures, repository: repository, category: 'Fruits'));
    await tester.enterText(find.byType(TextField), 'mango');
    await tester.pump(const Duration(milliseconds: 100));
    expect(shownProducts(tester), ['apple', 'banana', 'mango']);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(shownProducts(tester), ['mango']);
    await tapAndSettle(tester, find.bySemanticsLabel('Dairy, 1 product'));
    expect(find.text('No matching products'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('Clear search'));
    expect(shownProducts(tester), ['milk']);
  });

  testWidgets('cart add from a category card is confirmed by the shared cart',
      (tester) async {
    await pumpPhone(
        tester,
        ExploreTestApp(
            fixtures: fixtures, repository: repository, category: 'Dairy'));
    fixtures.cart.add(GetCartItemsEvent());
    await settle(tester);
    await tapAndSettle(tester, find.byTooltip('Add Fixture milk to cart'));
    expect(fixtures.cartRepository.actions, ['add:milk']);
    expect(find.text('1'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('narrow 320px at 200% text uses category chips, dark=$dark',
        (tester) async {
      await pumpPhone(
          tester,
          ExploreTestApp(
              fixtures: fixtures,
              repository: repository,
              category: 'Fruits',
              dark: dark,
              textScale: 2),
          size: const Size(320, 640));
      expect(find.byType(CategorySidebar), findsNothing);
      expect(find.byType(CategoryChipBar), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tapAndSettle(tester, find.byTooltip('Filter products'));
      expect(find.text('Show results'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('landing fits 320px at 200% text, dark=$dark', (tester) async {
      await pumpPhone(
          tester,
          ExploreTestApp(
              fixtures: fixtures,
              repository: repository,
              dark: dark,
              textScale: 2),
          size: const Size(320, 640));
      expect(find.text('Shop by category'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('360px phone keeps the sidebar and scrolls without overflow',
      (tester) async {
    await pumpPhone(
        tester,
        ExploreTestApp(
            fixtures: fixtures, repository: repository, category: 'Fruits'),
        size: const Size(360, 720));
    expect(find.byType(CategorySidebar), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('Fixture mangoes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tablet width shows a wider sidebar and multiple columns',
      (tester) async {
    await pumpPhone(
        tester,
        ExploreTestApp(
            fixtures: fixtures, repository: repository, category: 'Fruits'),
        size: const Size(900, 700));
    expect(tester.getSize(find.byType(CategorySidebar)).width, 112);
    final first = tester.getTopLeft(find.byType(ProductCard).at(0));
    final second = tester.getTopLeft(find.byType(ProductCard).at(1));
    expect(first.dy, second.dy);
  });

  testWidgets('category products switch to list rows and keep sorting',
      (tester) async {
    await pumpPhone(
        tester,
        ExploreTestApp(
            fixtures: fixtures, repository: repository, category: 'Fruits'));
    await tapAndSettle(tester, find.byTooltip('List view'));
    expect(find.byType(ProductListTile), findsNWidgets(3));
    expect(find.byType(ProductCard), findsNothing);
    expect(find.text('3 products'), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip('Grid view'));
    expect(shownProducts(tester), ['apple', 'banana', 'mango']);
    expect(tester.takeException(), isNull);
  });
}
