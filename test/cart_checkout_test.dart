import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/domain/utils/address/delivery_address.dart';
import 'package:rizqmart/features/domain/utils/cart/cart_line.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_state.dart';
import 'package:rizqmart/features/presentation/cubits/checkout/checkout_calculation_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/checkout/checkout_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/apply_coupon_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'helpers/checkout_test_app.dart';
import 'helpers/home_test_app.dart';

ProductEntities withStock(ProductEntities product, int? stock,
        {Object? mrp = 100}) =>
    ProductEntities(
        id: product.id,
        name: product.name,
        category: product.category,
        brand: product.brand,
        discount: product.discount,
        variantDetails: [
          {
            ...product.variantDetails.first,
            'quantity': stock,
            'mrp': mrp,
          }
        ]);

void main() {
  group('cart lines', () {
    test('use live stock when the catalog is loaded, else the snapshot', () {
      final item = cartItem(homeProduct, 2);
      expect(CartLine.of(item, null).problem, isNull);
      expect(CartLine.of(item, [withStock(homeProduct, 0)]).problem,
          CartLineProblem.outOfStock);
      final limited = CartLine.of(item, [withStock(homeProduct, 1)]);
      expect(limited.problem, CartLineProblem.exceedsStock);
      expect(limited.problemMessage, 'Only 1 left');
      expect(limited.maxQuantity, 1);
      expect(CartLine.of(item, [fruitProduct]).problem,
          CartLineProblem.unavailable);
      expect(CartLine.of(item, [withStock(homeProduct, 50)]).maxQuantity,
          CartLine.cartLimit);
    });

    test('malformed cart prices block checkout instead of charging ₹0', () {
      final line = CartLine.of(
          cartItem(withStock(homeProduct, 3, mrp: 'free'), 1), null);
      expect(line.problem, CartLineProblem.priceUnavailable);
      expect(line.lineTotal, isNull);
    });
  });

  group('checkout totals', () {
    test('match the existing fee, discount and coupon rules', () {
      final calc = CheckoutCalculationCubit();
      final coupons = ApplyCouponCubit();
      final items = [cartItem(homeProduct, 2)];
      calc.calculate(items);
      expect(calc.state.totalMrp, 200);
      expect(calc.state.subtotal, 180);
      expect(calc.state.totalSavings, 20);
      expect(calc.state.deliveryFee, 0);
      coupons.applyCoupon(homeCoupon(), items, calc.state.deliveryFee);
      calc.calculate(items, coupon: coupons.state.appliedCoupon);
      expect(calc.state.couponDiscount, 18);
      expect(calc.state.totalCost, 162);

      final small = [cartItem(homeProduct, 1)];
      calc.calculate(small);
      coupons.revalidate(small, calc.state.deliveryFee);
      expect(coupons.state.appliedCoupon, isNull);
      expect(coupons.state.error, contains('Minimum order value'));
      calc.calculate(small, coupon: coupons.state.appliedCoupon);
      expect(calc.state.deliveryFee, CheckoutCalculationCubit.deliveryCharge);
      expect(calc.state.totalCost, 130);
      calc.close();
      coupons.close();
    });
  });

  group('checkout cubit', () {
    late CheckoutFixtures fixtures;
    setUp(() => fixtures = CheckoutFixtures());
    tearDown(() => fixtures.close());

    CheckoutCubit cubit() =>
        CheckoutCubit(profiles: fixtures.profiles, auth: fixtures.home.auth);

    test('keeps the chosen address in sync with the saved list', () {
      final checkout = cubit();
      checkout.syncAddresses([otherAddress, fixtureAddress]);
      expect(checkout.state.address?.id, fixtureAddress.id);
      checkout.selectAddress(otherAddress);
      final edited = otherAddress.copyWith(city: 'Edited City');
      checkout.syncAddresses([fixtureAddress, edited]);
      expect(checkout.state.address, edited);
      checkout.syncAddresses([fixtureAddress]);
      expect(checkout.state.address, fixtureAddress);
      checkout.syncAddresses([]);
      expect(checkout.state.address, isNull);
      checkout.close();
    });

    test('prepares the pending order with address, notes and coupon', () async {
      final checkout = cubit();
      final calc = CheckoutCalculationCubit();
      final items = [cartItem(homeProduct, 2)];
      final coupon = homeCoupon();
      calc.calculate(items, coupon: coupon);

      expect(await checkout.prepareOrder(items: items, totals: calc.state),
          isNull);
      expect(checkout.state.error, contains('delivery address'));

      checkout
        ..selectAddress(fixtureAddress)
        ..setNotes('  Ring twice ');
      final order = await checkout.prepareOrder(
          items: items, totals: calc.state, coupon: coupon);
      expect(order, isNotNull);
      expect(order!.userId, 'offline');
      expect(order.deliveryAddress, formatDeliveryAddress(fixtureAddress));
      expect(order.deliveryMethod, CheckoutCubit.deliveryMethod);
      expect(order.deliveryNotes, 'Ring twice');
      expect(order.userName, 'Profile Name');
      expect(order.userPhone, '9876543210');
      expect(order.subtotal, 180);
      expect(order.discount, 38);
      expect(order.totalCost, 162);
      expect(order.couponId, coupon.id);
      expect(order.discountAmount, 18);
      expect(order.status, 'pending_payment');
      expect(checkout.state.preparing, isFalse);

      fixtures.profiles.failure = const NetworkFailure('offline');
      calc.calculate(items);
      final fallback = await checkout.prepareOrder(
          items: items, totals: calc.state, coupon: coupon);
      expect(fallback!.userName, 'Offline User');
      expect(fallback.userPhone, fixtureAddress.phoneNumber);
      expect(fallback.couponId, isNull,
          reason: 'a coupon the totals did not apply is not recorded');
      checkout.close();
      calc.close();
    });
  });

  test('a failed cart action restores the items after the error', () async {
    final fixtures = CheckoutFixtures()..start([cartItem(homeProduct, 1)]);
    final cart = fixtures.home.cart;
    await cart.stream.firstWhere((state) => state is CartLoadedState);
    fixtures.home.cartRepository.failWrites = true;
    final states = <CartState>[];
    final sub = cart.stream.listen(states.add);
    cart.add(const IncrementQuantityEvent('rice_variant_0'));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(states.first, isA<CartErrorState>());
    expect(states.last, isA<CartLoadedState>());
    expect(cart.state, isA<CartLoadedState>());
    await sub.cancel();
    await fixtures.close();
  });

  group('cart page', () {
    late CheckoutFixtures fixtures;
    setUp(() => fixtures = CheckoutFixtures());
    tearDown(() => fixtures.close());

    testWidgets('shows items, totals and savings and opens checkout',
        (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      fixtures.start([cartItem(homeProduct, 2)]);
      await tester.pumpWidget(CheckoutTestApp(fixtures: fixtures));
      await checkoutSettle(tester);
      expect(find.text('My cart (2)'), findsOneWidget);
      expect(find.text('Offline rice'), findsOneWidget);
      expect(find.text('1 kg'), findsOneWidget);
      expect(find.text('₹90.00'), findsOneWidget);
      // Line total, price summary total and the sticky bar.
      expect(find.text('₹180.00'), findsNWidgets(3));
      expect(find.text('Price summary'), findsOneWidget);
      expect(find.text('₹200.00'), findsOneWidget);
      expect(find.text('−₹20.00'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('You save ₹20.00'), findsOneWidget);
      await tester.tap(find.text('Checkout'));
      await checkoutSettle(tester);
      expect(find.text('Bill details'), findsOneWidget);
    });

    testWidgets('stock problems block checkout and can be fixed',
        (tester) async {
      fixtures.start([cartItem(homeProduct, 3), cartItem(fruitProduct, 1)]);
      fixtures.home.catalogRepository.products = [
        withStock(homeProduct, 2),
        fruitProduct
      ];
      await tester.pumpWidget(CheckoutTestApp(fixtures: fixtures));
      await checkoutSettle(tester);
      expect(find.text('Only 2 left'), findsOneWidget);
      expect(find.text('Out of stock'), findsOneWidget);
      expect(find.text('Fix 2 items to continue'), findsOneWidget);
      final checkout = find.widgetWithText(FilledButton, 'Checkout');
      expect(tester.widget<FilledButton>(checkout).onPressed, isNull);

      await tester.tap(find.text('Set quantity to 2'));
      await checkoutSettle(tester);
      expect(fixtures.home.cartRepository.actions,
          contains('quantity:rice_variant_0:2'));

      await tester.tap(find.byTooltip('Remove Offline apples'));
      await checkoutSettle(tester);
      expect(fixtures.home.cartRepository.actions,
          contains('remove:apple_variant_0'));
      expect(find.text('Offline apples'), findsNothing);
      expect(find.text('Removed Offline apples'), findsOneWidget);
      expect(tester.widget<FilledButton>(checkout).onPressed, isNotNull);
    });

    testWidgets('swipe removes a row and undo puts it back', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      fixtures.start([cartItem(homeProduct, 1), cartItem(fruitProduct, 1)]);
      await tester.pumpWidget(CheckoutTestApp(fixtures: fixtures));
      await checkoutSettle(tester);
      await tester.drag(find.text('Offline rice'), const Offset(-600, 0));
      await checkoutSettle(tester);
      expect(fixtures.home.cartRepository.actions,
          contains('remove:rice_variant_0'));
      expect(find.text('Offline rice'), findsNothing);
      await tester.tap(find.text('Undo'));
      await checkoutSettle(tester);
      expect(fixtures.home.cartRepository.actions, contains('add:rice'));
      expect(find.text('Offline rice'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove Offline rice'));
      await checkoutSettle(tester);
      expect(find.text('Offline rice'), findsNothing);
      expect(find.text('Offline apples'), findsOneWidget);
    });

    testWidgets('a failed removal brings the row back', (tester) async {
      fixtures.start([cartItem(homeProduct, 1)]);
      await tester.pumpWidget(CheckoutTestApp(fixtures: fixtures));
      await checkoutSettle(tester);
      fixtures.home.cartRepository.failWrites = true;
      await tester.tap(find.byTooltip('Remove Offline rice'));
      await checkoutSettle(tester);
      expect(find.textContaining('Offline cart update failed'), findsOneWidget);
      expect(find.text('Offline rice'), findsOneWidget);
    });

    testWidgets('failed updates keep the cart visible with a message',
        (tester) async {
      fixtures.start([cartItem(homeProduct, 1)]);
      await tester.pumpWidget(CheckoutTestApp(fixtures: fixtures));
      await checkoutSettle(tester);
      fixtures.home.cartRepository.failWrites = true;
      await tester.tap(find.byTooltip('Increase quantity'));
      await checkoutSettle(tester);
      expect(find.textContaining('Offline cart update failed'), findsOneWidget);
      expect(find.text('Offline rice'), findsOneWidget);
    });

    testWidgets('empty cart offers a way back to shopping', (tester) async {
      fixtures.start([]);
      await tester.pumpWidget(CheckoutTestApp(fixtures: fixtures));
      await checkoutSettle(tester);
      expect(find.text('Your cart is empty'), findsOneWidget);
      expect(find.text('Start shopping'), findsOneWidget);
    });
  });

  group('checkout page', () {
    late CheckoutFixtures fixtures;
    setUp(() => fixtures = CheckoutFixtures());
    tearDown(() => fixtures.close());

    Future<void> open(WidgetTester tester, {double textScale = 1}) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(CheckoutTestApp(
          fixtures: fixtures,
          initialRoute: AppRoutes.checkout,
          textScale: textScale));
      await checkoutSettle(tester);
    }

    testWidgets('long orders show three items until expanded', (tester) async {
      ProductEntities extra(int i) => ProductEntities(
              id: 'extra$i',
              name: 'Extra item $i',
              category: 'Pantry',
              brand: 'Fixture',
              variantDetails: const [
                {'unitName': '1', 'unitType': 'kg', 'mrp': 10, 'quantity': 9}
              ]);
      fixtures.start([for (var i = 0; i < 5; i++) cartItem(extra(i), 1)]);
      await open(tester);
      expect(find.text('5 items'), findsOneWidget);
      expect(find.text('Extra item 2'), findsOneWidget);
      expect(find.text('Extra item 3'), findsNothing);
      await tester.tap(find.text('Show all 5 products'));
      await checkoutSettle(tester);
      expect(find.text('Extra item 4'), findsOneWidget);
      expect(find.text('Show less'), findsOneWidget);
    });

    testWidgets('shows the default address and the bill', (tester) async {
      fixtures.start([cartItem(homeProduct, 2)]);
      await open(tester);
      expect(find.text(fixtureAddress.fullName), findsOneWidget);
      expect(find.text(addressSummary(fixtureAddress)), findsOneWidget);
      expect(find.text('Item total (MRP)'), findsOneWidget);
      expect(find.text('-₹20.00'), findsOneWidget);
      expect(find.text('Free'), findsOneWidget);
      expect(find.text('₹180.00'), findsWidgets);
      expect(find.text('Quick Delivery'), findsNothing);
    });

    testWidgets('coupon can be applied and removed and follows the cart',
        (tester) async {
      fixtures.start([cartItem(homeProduct, 2)]);
      await open(tester);
      await tester.tap(find.text('Apply a coupon'));
      await checkoutSettle(tester);
      expect(find.text('Available offers'), findsOneWidget);
      await tester.tap(find.text('OFFLINE10'));
      await checkoutSettle(tester);
      expect(find.text('OFFLINE10 applied'), findsOneWidget);
      expect(find.text('-₹18.00'), findsOneWidget);
      expect(find.text('₹162.00'), findsWidgets);

      await tester.tap(find.text('Remove'));
      await checkoutSettle(tester);
      expect(find.text('Apply a coupon'), findsOneWidget);
      expect(find.text('₹180.00'), findsWidgets);

      await tester.tap(find.text('Apply a coupon'));
      await checkoutSettle(tester);
      await tester.tap(find.text('OFFLINE10'));
      await checkoutSettle(tester);
      fixtures.home.cart.add(
          const UpdateQuantityEvent(cartItemId: 'rice_variant_0', count: 1));
      await checkoutSettle(tester);
      expect(find.text('Apply a coupon'), findsOneWidget);
      expect(find.textContaining('OFFLINE10 removed'), findsOneWidget);
      expect(find.text('₹40.00'), findsOneWidget);
      expect(find.text('₹130.00'), findsWidgets);
    });

    testWidgets('ineligible coupons explain why and cannot be applied',
        (tester) async {
      fixtures.start([cartItem(homeProduct, 1)]);
      await open(tester);
      await tester.tap(find.text('Apply a coupon'));
      await checkoutSettle(tester);
      expect(find.textContaining('Minimum order value'), findsOneWidget);
      await tester.tap(find.text('OFFLINE10'));
      await checkoutSettle(tester);
      expect(find.text('Available offers'), findsOneWidget);
    });

    testWidgets('address change is kept and passed to the picker',
        (tester) async {
      fixtures.start([cartItem(homeProduct, 2)]);
      await open(tester);
      await tester.tap(find.text('Change'));
      await checkoutSettle(tester);
      expect(find.text('Selecting from ${fixtureAddress.id}'), findsOneWidget);
      await tester.tap(find.text('Select fixture Work address'));
      await checkoutSettle(tester);
      expect(find.text(addressSummary(otherAddress)), findsOneWidget);
    });

    testWidgets('without an address continue is off until one is added',
        (tester) async {
      fixtures.home.address.addresses = [];
      fixtures.home.address.send(const AddressesLoadedState(addresses: []));
      fixtures.start([cartItem(homeProduct, 1)]);
      await open(tester);
      expect(find.text('Add a delivery address to continue'), findsOneWidget);
      final button = find.widgetWithText(FilledButton, 'Continue to payment');
      expect(tester.widget<FilledButton>(button).onPressed, isNull);

      fixtures.home.address.addresses = [fixtureAddress];
      await tester.tap(find.text('Add address'));
      await checkoutSettle(tester);
      expect(find.text(AppRoutes.addAddress), findsOneWidget);
      await tester.pageBack();
      await checkoutSettle(tester);
      expect(find.text(fixtureAddress.fullName), findsOneWidget);
      expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
    });

    testWidgets('stock lost during checkout disables continue', (tester) async {
      fixtures.start([cartItem(homeProduct, 1)]);
      await open(tester);
      fixtures.home.catalogRepository.publish([withStock(homeProduct, 0)]);
      await checkoutSettle(tester);
      expect(find.text('Out of stock'), findsOneWidget);
      expect(
          find.text('Fix the items in your cart to continue'), findsOneWidget);
      final button = find.widgetWithText(FilledButton, 'Continue to payment');
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
    });

    testWidgets('empty cart on checkout points back to the cart',
        (tester) async {
      fixtures.start([]);
      await open(tester);
      expect(find.text('Back to cart'), findsOneWidget);
      await tester.tap(find.text('Back to cart'));
      await checkoutSettle(tester);
      expect(find.text('Your cart is empty'), findsOneWidget);
    });

    for (final dark in [false, true]) {
      testWidgets('checkout fits 320px at 200% text, dark=$dark',
          (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        fixtures.start([cartItem(homeProduct, 2)]);
        await tester.pumpWidget(CheckoutTestApp(
            fixtures: fixtures,
            initialRoute: AppRoutes.checkout,
            textScale: 2,
            dark: dark));
        await checkoutSettle(tester);
        expect(tester.takeException(), isNull);
        await tester.pageBack();
        await checkoutSettle(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
