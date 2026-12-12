import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/domain/entities/main/user_profile_entities.dart';
import 'package:rizqmart/features/domain/repositories/main/user_profile_repository.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_event.dart';
import 'package:rizqmart/features/presentation/pages/main/cart/cart_page.dart';
import 'package:rizqmart/features/presentation/pages/main/checkout/checkout_page.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'home_test_app.dart';

CartEntities cartItem(ProductEntities product, int count) => CartEntities(
    id: product.id,
    name: product.name,
    brand: product.brand,
    description: product.description,
    variantDetails: product.variantDetails,
    count: count,
    variantIndex: 0,
    userId: 'offline',
    discount: product.discount);

class ProfileFixtureRepository implements UserProfileRepository {
  Failure? failure;
  @override
  Future<Either<Failure, UserProfileEntities>> getUserProfile(
          String userId) async =>
      failure != null
          ? Left(failure!)
          : Right(UserProfileEntities(
              userId: userId,
              name: 'Profile Name',
              email: 'profile@example.com',
              phoneNumber: '9876543210',
              updatedAt: DateTime(2026)));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class CheckoutFixtures {
  final home = HomeFixtures();
  final profiles = ProfileFixtureRepository();

  /// Seeds the cart and starts the shared streams like the app shell does.
  void start(List<CartEntities> items) {
    home.cartRepository.items = items;
    home.cart.add(const GetCartItemsEvent());
  }

  Future<void> close() => home.close();
}

class CheckoutTestApp extends StatelessWidget {
  final CheckoutFixtures fixtures;
  final String initialRoute;
  final bool dark;
  final double textScale;
  const CheckoutTestApp(
      {super.key,
      required this.fixtures,
      this.initialRoute = AppRoutes.cart,
      this.dark = false,
      this.textScale = 1});

  Route<dynamic> _route(RouteSettings settings) => MaterialPageRoute(
      settings: settings,
      builder: (context) {
        switch (settings.name) {
          case AppRoutes.cart:
            return CartPage(auth: fixtures.home.auth);
          case AppRoutes.checkout:
            return CheckoutPage(
                auth: fixtures.home.auth, profiles: fixtures.profiles);
          case AppRoutes.selectAddress:
            final args = settings.arguments as Map;
            return Scaffold(
                body: Column(children: [
              Text('Selecting from ${args['selectedAddressId']}'),
              TextButton(
                  onPressed: () => Navigator.pop(context, otherAddress),
                  child: const Text('Select fixture Work address')),
            ]));
        }
        return Scaffold(
            appBar: AppBar(title: Text(settings.name ?? 'Offline route')));
      });

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: fixtures.home.catalog),
            BlocProvider.value(value: fixtures.home.cart),
            BlocProvider.value(value: fixtures.home.coupons),
            BlocProvider.value(value: fixtures.home.navigation),
            BlocProvider<AddressBloc>.value(value: fixtures.home.address),
          ],
          child: MaterialApp(
              theme: dark ? AppTheme.dark : AppTheme.light,
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(textScale)),
                  child: child!),
              onGenerateInitialRoutes: (_) => initialRoute == AppRoutes.cart
                  ? [_route(const RouteSettings(name: AppRoutes.cart))]
                  : [
                      _route(const RouteSettings(name: AppRoutes.cart)),
                      _route(RouteSettings(name: initialRoute)),
                    ],
              onGenerateRoute: _route));
}

Future<void> checkoutSettle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}
