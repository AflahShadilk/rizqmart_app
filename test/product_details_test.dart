import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/domain/entities/main/wish_list_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/product_card.dart';
import 'package:rizqmart/features/presentation/pages/main/product_details/reviews_page.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';
import 'helpers/home_test_app.dart';
import 'helpers/product_test_app.dart';

WishListEntities savedItem(String productId, int variant,
        {List<Map<String, dynamic>>? variants}) =>
    WishListEntities(
        id: '${productId}_variant_$variant',
        name: 'Saved $productId',
        brand: 'Saved',
        variantDetails: variants ?? detailProduct.variantDetails,
        variantIndex: variant,
        userId: 'offline');

Future<void> tapProduct(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await productSettle(tester);
}

void main() {
  late ProductFixtures fixtures;

  setUp(() {
    fixtures = ProductFixtures()..register();
    fixtures.home.couponRepository.coupons = [
      homeCoupon(ids: ['oil']),
      homeCoupon(id: 'other', ids: ['rice']),
    ];
  });

  tearDown(() async {
    await fixtures.close();
  });

  Future<void> pump(WidgetTester tester, Widget app,
      {Size size = const Size(420, 900)}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    fixtures.home.cart.add(const GetCartItemsEvent());
    await tester.pumpWidget(app);
    await productSettle(tester);
  }

  testWidgets('details show live price, stock, rating, offers and reviews',
      (tester) async {
    await pump(tester, ProductTestApp(fixtures: fixtures));
    expect(fixtures.products.requested, ['oil']);
    // Price block, pack-size card and the sticky bar.
    expect(find.text('₹90.00'), findsNWidgets(3));
    expect(find.text('₹100.00'), findsOneWidget);
    expect(find.text('10% off'), findsOneWidget);
    expect(find.text('Only 3 left'), findsOneWidget);
    expect(find.text('(4 reviews)'), findsOneWidget);
    expect(find.textContaining('with OFFLINE10'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Fixture review 2'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Fixture review 3'), findsNothing);
    expect(find.text('See all 4 reviews'), findsOneWidget);
    expect(find.text('Write a review'), findsNothing);
  });

  testWidgets('variant change updates price and stock and blocks purchase',
      (tester) async {
    await pump(tester, ProductTestApp(fixtures: fixtures));
    await tapProduct(tester, find.byKey(const ValueKey('variant-1')));
    final add = tester.widget<ButtonStyleButton>(find.ancestor(
        of: find.text('Out of stock').last,
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)));
    expect(add.onPressed, isNull);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 2000));
    await tester.pumpAndSettle();
    // Price block, selected pack-size card and the sticky bar.
    expect(find.text('₹162.00'), findsNWidgets(3));
    // Stock chip, pack-size card and the disabled bar button.
    expect(find.text('Out of stock'), findsNWidgets(3));
  });

  testWidgets(
      'add turns into a stepper capped by stock; success waits for the cart',
      (tester) async {
    await pump(tester, ProductTestApp(fixtures: fixtures));
    await tapProduct(tester, find.text('Add to cart'));
    expect(fixtures.home.cartRepository.actions, ['add:oil']);
    expect(find.text('Added to cart'), findsOneWidget);
    expect(find.text('1 in your cart'), findsOneWidget);
    expect(find.text('View cart'), findsWidgets);
    final increase = find.byTooltip('Increase quantity');
    await tapProduct(tester, increase);
    await tapProduct(tester, increase);
    expect(fixtures.home.cartRepository.items.single.count, 3);
    expect(find.text('3 in your cart'), findsOneWidget);
    expect(find.text('₹270.00'), findsOneWidget);
    expect(
        tester
            .widget<IconButton>(find.ancestor(
                of: find.byIcon(Icons.add_rounded),
                matching: find.byType(IconButton)))
            .onPressed,
        isNull);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('cart failure never reports success', (tester) async {
    fixtures.home.cartRepository.failWrites = true;
    await pump(tester, ProductTestApp(fixtures: fixtures));
    await tapProduct(tester, find.text('Add to cart'));
    expect(find.textContaining('Offline cart update failed'), findsOneWidget);
    expect(find.text('Added to cart'), findsNothing);
    expect(find.text('Add to cart'), findsOneWidget);
  });

  testWidgets('wishlist snapshot loads the live product and saved variant',
      (tester) async {
    await pump(
        tester,
        ProductTestApp(
            fixtures: fixtures, product: savedItem('oil', 1), variantIndex: 1));
    expect(fixtures.products.requested, ['oil']);
    expect(find.widgetWithText(AppBar, 'Fixture oil'), findsOneWidget);
    expect(find.text('₹162.00'), findsWidgets);
  });

  testWidgets('a failed refresh keeps the saved details with a notice',
      (tester) async {
    fixtures.products.failure = const NetworkFailure('offline');
    await pump(tester, ProductTestApp(fixtures: fixtures));
    expect(find.text('Unable to refresh this product. Showing saved details.'),
        findsOneWidget);
    expect(find.text('₹90.00'), findsWidgets);
  });

  testWidgets('purchasers can write a review and see it confirmed',
      (tester) async {
    fixtures.reviews.purchased = true;
    await pump(tester, ProductTestApp(fixtures: fixtures));
    await tester.scrollUntilVisible(find.text('Write a review'), 200,
        scrollable: find.byType(Scrollable).first);
    await tapProduct(tester, find.text('Write a review'));
    await tester.enterText(find.byType(TextField), 'Great fixture oil');
    await tapProduct(tester, find.text('Submit'));
    expect(fixtures.reviews.added.single.comment, 'Great fixture oil');
    expect(fixtures.reviews.added.single.variantName, '500 ml');
    expect(find.text('Thanks, your review is saved'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Edit your review'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Great fixture oil'), findsOneWidget);
  });

  testWidgets('a failed purchase check still shows reviews', (tester) async {
    fixtures.reviews.failPurchaseCheck = true;
    await pump(tester, ProductTestApp(fixtures: fixtures));
    await tester.scrollUntilVisible(find.text('Fixture review 0'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Write a review'), findsNothing);
  });

  testWidgets('See all opens every review with the same data', (tester) async {
    await pump(tester, ProductTestApp(fixtures: fixtures));
    await tester.scrollUntilVisible(find.text('See all 4 reviews'), 200,
        scrollable: find.byType(Scrollable).first);
    await tapProduct(tester, find.text('See all 4 reviews'));
    expect(find.byType(ReviewsPage), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Fixture review 3'), 200,
        scrollable: find.byType(Scrollable).last);
    expect(find.text('Fixture review 3'), findsOneWidget);
  });

  testWidgets('wishlist uses live catalog data and handles removed products',
      (tester) async {
    fixtures.home.wishlistRepository.items = [
      savedItem('rice', 0, variants: homeProduct.variantDetails),
      savedItem('ghost', 0),
    ];
    await pump(tester, ProductTestApp(fixtures: fixtures, wishlist: true));
    expect(find.text('Wishlist (2)'), findsOneWidget);
    final card = tester.widget<ProductCard>(find.byType(ProductCard));
    expect(card.product.id, 'rice');
    expect(find.text('₹90.00'), findsOneWidget);
    expect(find.text('No longer available'), findsOneWidget);
    await tapProduct(tester, find.text('Remove'));
    expect(find.text('Wishlist (1)'), findsOneWidget);
    expect(find.text('No longer available'), findsNothing);
  });

  testWidgets('wishlist switches to the list view', (tester) async {
    fixtures.home.wishlistRepository.items = [
      savedItem('rice', 0, variants: homeProduct.variantDetails),
    ];
    await pump(tester, ProductTestApp(fixtures: fixtures, wishlist: true));
    expect(find.byType(ProductCard), findsOneWidget);
    await tapProduct(tester, find.byTooltip('List view'));
    expect(find.byType(ProductListTile), findsOneWidget);
    expect(find.byType(ProductCard), findsNothing);
    expect(find.text('₹90.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty wishlist offers a way back to shopping', (tester) async {
    await pump(tester, ProductTestApp(fixtures: fixtures, wishlist: true));
    expect(find.text('Your wishlist is empty'), findsOneWidget);
    expect(find.text('Continue shopping'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('details fit 320px at 200% text, dark=$dark', (tester) async {
      await pump(
          tester, ProductTestApp(fixtures: fixtures, dark: dark, textScale: 2),
          size: const Size(320, 640));
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('wide screens place the gallery beside the details',
      (tester) async {
    await pump(tester, ProductTestApp(fixtures: fixtures),
        size: const Size(1100, 800));
    final gallery = tester.getRect(find.byType(ProductImage).first);
    final details = tester.getRect(find.text('Choose a pack size'));
    expect(gallery.right, lessThanOrEqualTo(details.left));
    expect(tester.takeException(), isNull);
  });
}
