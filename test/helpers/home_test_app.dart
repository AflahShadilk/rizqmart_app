import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/data/model/main/notification_model.dart';
import 'package:rizqmart/features/data/repository/main/notification_repository.dart';
import 'package:rizqmart/features/domain/entities/main/address_entities.dart';
import 'package:rizqmart/features/domain/entities/main/cart_entities.dart';
import 'package:rizqmart/features/domain/entities/main/coupon_entity.dart';
import 'package:rizqmart/features/domain/entities/main/product_entities.dart';
import 'package:rizqmart/features/domain/entities/main/wish_list_entities.dart';
import 'package:rizqmart/features/domain/repositories/main/cart_repository.dart';
import 'package:rizqmart/features/domain/repositories/main/coupon_repository.dart';
import 'package:rizqmart/features/domain/repositories/main/dashboard_repository.dart';
import 'package:rizqmart/features/domain/repositories/main/wish_list_repository.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/add_to_cart_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/clear_cart_item_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/decreament_cart_item_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/get_cart_items_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/increment_cart_item_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/remove_from_cart_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/cart/update_cartitem_quantity_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/coupon/get_active_coupons_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/dashboard/get_product_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wishlist/add_to_wish_list_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wishlist/delete_frm_wish_list_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wishlist/get_all_wish_list_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/wishlist/wish_list_toggle_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/cart/cart_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_state.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/product_layout/product_layout_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/dashboard_page.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/notifications_page.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/see_all_page.dart';
import 'package:rizqmart/features/presentation/pages/main/navbar/navigation_bar.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';

const homeProduct = ProductEntities(
    id: 'rice',
    name: 'Offline rice',
    category: 'Pantry',
    brand: 'Fixture',
    discount: 10,
    variantDetails: [
      {
        'unitName': '1',
        'unitType': 'kg',
        'mrp': 100,
        'quantity': 3,
        'imageUrls': <String>[]
      }
    ]);
const fruitProduct = ProductEntities(
    id: 'apple',
    name: 'Offline apples',
    category: 'Fruit',
    brand: 'Orchard',
    variantDetails: [
      {
        'unitName': '500',
        'unitType': 'g',
        'mrp': 80,
        'quantity': 0,
        'imageUrls': <String>[]
      }
    ]);
final fixtureAddress = AddressEntities(
    id: 'home',
    userId: 'offline',
    label: 'Home',
    fullName: 'Offline User',
    phoneNumber: '0000000000',
    address1: 'Test street',
    address2: '',
    city: 'Test City',
    state: 'Test State',
    pincode: '000000',
    isDefault: true,
    createdAt: DateTime(2026));
final otherAddress = fixtureAddress.copyWith(
    id: 'work', label: 'Work', address1: 'Other street', isDefault: false);
CouponEntity homeCoupon(
        {String id = 'coupon',
        double percentage = 10,
        double amount = 0,
        bool active = true,
        DateTime? expiry,
        List<String> ids = const ['rice']}) =>
    CouponEntity(
        id: id,
        name: 'OFFLINE10',
        amount: amount,
        applicableProductIds: ids,
        createdAt: DateTime(2026),
        expiryDate: expiry ?? DateTime.now().add(const Duration(days: 10)),
        imageurl: '',
        isActive: active,
        minOrderValue: 100,
        percentage: percentage,
        usageLimit: 10);
NotificationModel homeNotification(
        {String id = 'notice',
        String type = 'order',
        bool read = false,
        Map<String, dynamic>? data,
        String? referenceId}) =>
    NotificationModel(
        id: id,
        title: 'Offline update $id',
        body: 'This is a notification fixture.',
        timestamp: DateTime(2026, 12, 10),
        isRead: read,
        type: type,
        data: data,
        referenceId: referenceId);

class HomeUser implements User {
  @override
  String get uid => 'offline';
  @override
  String? get email => 'fixture@example.com';
  @override
  String? get displayName => 'Offline User';
  @override
  String? get photoURL => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class HomeAuth implements FirebaseAuth {
  @override
  final User? currentUser;
  HomeAuth(this.currentUser);
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Stream<T> fixtureStream<T>(
    T initial, Stream<T> updates, void Function() onCancel) {
  return Stream<T>.multi((controller) {
    controller.add(initial);
    final forwarding =
        updates.listen(controller.add, onError: controller.addError);
    controller.onCancel = () {
      onCancel();
      return forwarding.cancel();
    };
  });
}

class HomeCatalogRepository implements DashboardRepository {
  List<ProductEntities> products = [homeProduct, fruitProduct];
  Failure? failure;
  final updates =
      StreamController<Either<Failure, List<ProductEntities>>>.broadcast();
  int subscriptions = 0;
  int cancellations = 0;
  @override
  Stream<Either<Failure, List<ProductEntities>>> getAllProducts() {
    subscriptions++;
    return fixtureStream(failure == null ? Right(products) : Left(failure!),
        updates.stream, () => cancellations++);
  }

  void publish(List<ProductEntities> value) {
    products = value;
    updates.add(Right(value));
  }

  @override
  Stream<Either<Failure, ProductEntities>> getProductById(String id) =>
      throw UnimplementedError();
}

class HomeCartRepository implements CartRepository {
  List<CartEntities> items = [];
  final updates =
      StreamController<Either<Failure, List<CartEntities>>>.broadcast();
  final actions = <String>[];
  bool failWrites = false;
  int subscriptions = 0;
  int cancellations = 0;
  @override
  Stream<Either<Failure, List<CartEntities>>> getCartItems() {
    subscriptions++;
    return fixtureStream(Right<Failure, List<CartEntities>>(items),
        updates.stream, () => cancellations++);
  }

  Future<Either<Failure, void>> _write(
      String action, void Function() change) async {
    actions.add(action);
    if (failWrites) {
      return const Left(NetworkFailure('Offline cart update failed'));
    }
    change();
    updates.add(Right(items));
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> addtoCart(String id, CartEntities item) =>
      _write('add:$id', () => items = [...items, item]);
  @override
  Future<Either<Failure, void>> removeCart(String id) => _write(
      'remove:$id',
      () => items = items
          .where((item) => '${item.id}_variant_${item.variantIndex}' != id)
          .toList());
  @override
  Future<Either<Failure, void>> updateQuantity(String id, int count) =>
      _write('quantity:$id:$count', () {
        items = items
            .where((item) =>
                count > 0 || '${item.id}_variant_${item.variantIndex}' != id)
            .map((item) {
          if ('${item.id}_variant_${item.variantIndex}' != id) return item;
          return CartEntities(
              id: item.id,
              name: item.name,
              brand: item.brand,
              description: item.description,
              variantDetails: item.variantDetails,
              count: count,
              variantIndex: item.variantIndex,
              userId: item.userId,
              discount: item.discount);
        }).toList();
      });
  CartEntities _find(String id) => items
      .firstWhere((item) => '${item.id}_variant_${item.variantIndex}' == id);
  @override
  Future<Either<Failure, void>> incrementQuantity(String id) =>
      updateQuantity(id, _find(id).count + 1);
  @override
  Future<Either<Failure, void>> decrementQuantity(String id) =>
      updateQuantity(id, _find(id).count - 1);
  @override
  Future<Either<Failure, void>> clearCart() =>
      _write('clear', () => items = []);
}

class HomeWishlistRepository implements WishListRepository {
  List<WishListEntities> items = [];
  final updates =
      StreamController<Either<Failure, List<WishListEntities>>>.broadcast();
  int subscriptions = 0;
  int cancellations = 0;
  bool failWrites = false;
  @override
  Stream<Either<Failure, List<WishListEntities>>> watchAll() {
    subscriptions++;
    return fixtureStream(Right<Failure, List<WishListEntities>>(items),
        updates.stream, () => cancellations++);
  }

  @override
  Future<Either<Failure, bool>> isFavorate(String id) async =>
      Right(items.any((item) => item.id == id));
  @override
  Future<Either<Failure, Unit>> add(String id, WishListEntities item) async {
    if (failWrites) {
      return const Left(NetworkFailure('Offline wishlist update failed'));
    }
    items = [...items, item];
    updates.add(Right(items));
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> delete(String id) async {
    items = items.where((item) => item.id != id).toList();
    updates.add(Right(items));
    return const Right(unit);
  }
}

class HomeCouponRepository implements CouponRepository {
  List<CouponEntity> coupons = [homeCoupon()];
  Failure? failure;
  int calls = 0;
  Future<Either<Failure, List<CouponEntity>>> Function()? response;
  @override
  Future<Either<Failure, List<CouponEntity>>> getActiveCoupons() async {
    calls++;
    if (response != null) return response!();
    return failure == null ? Right(coupons) : Left(failure!);
  }
}

class HomeNotificationRepository implements NotificationRepository {
  List<NotificationModel> items = [homeNotification()];
  final updates =
      StreamController<Either<Failure, List<NotificationModel>>>.broadcast();
  final requestedUsers = <String>[];
  int cancellations = 0;
  int writes = 0;
  Future<Either<Failure, void>> Function()? writeResponse;
  @override
  Stream<Either<Failure, List<NotificationModel>>> getNotifications(
      String userId) {
    requestedUsers.add(userId);
    return fixtureStream(Right<Failure, List<NotificationModel>>(items),
        updates.stream, () => cancellations++);
  }

  Future<Either<Failure, void>> _write(void Function() change) async {
    writes++;
    final result = await (writeResponse?.call() ??
        Future.value(const Right<Failure, void>(null)));
    return result.fold<Either<Failure, void>>((failure) => Left(failure), (_) {
      change();
      updates.add(Right(items));
      return const Right(null);
    });
  }

  NotificationModel _read(NotificationModel item) => NotificationModel(
      id: item.id,
      title: item.title,
      body: item.body,
      timestamp: item.timestamp,
      isRead: true,
      type: item.type,
      data: item.data,
      referenceId: item.referenceId);
  @override
  Future<Either<Failure, void>> markAsRead(String userId, String id) =>
      _write(() => items =
          items.map((item) => item.id == id ? _read(item) : item).toList());
  @override
  Future<Either<Failure, void>> markAllAsRead(String userId) =>
      _write(() => items = items.map(_read).toList());
  @override
  Future<Either<Failure, void>> clearAllNotifications(String userId) =>
      _write(() => items = []);
}

class HomeAddressBloc implements AddressBloc {
  AddressState _state =
      AddressesLoadedState(addresses: [fixtureAddress, otherAddress]);
  final _controller = StreamController<AddressState>.broadcast();
  final events = <AddressEvent>[];
  List<AddressEntities> addresses = [fixtureAddress, otherAddress];
  @override
  AddressState get state => _state;
  @override
  Stream<AddressState> get stream => _controller.stream;
  @override
  bool get isClosed => _controller.isClosed;
  void send(AddressState state) {
    _state = state;
    _controller.add(state);
  }

  @override
  void add(AddressEvent event) {
    events.add(event);
    if (event is LoadAddressesEvent) {
      send(AddressesLoadedState(addresses: addresses));
    }
    if (event is GetCurrentLocationEvent) {
      send(const LocationLoadedState(
          latitude: 1,
          longitude: 1,
          accuracy: 1,
          addressName: 'Offline current location'));
    }
  }

  @override
  Future<void> close() => _controller.close();
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class HomeFixtures {
  final FirebaseAuth auth;
  final catalogRepository = HomeCatalogRepository();
  final cartRepository = HomeCartRepository();
  final wishlistRepository = HomeWishlistRepository();
  final couponRepository = HomeCouponRepository();
  final notificationRepository = HomeNotificationRepository();
  final address = HomeAddressBloc();
  final navigation = NavigationCubit();
  final layout =
      ProductLayoutCubit(prefs: () async => throw UnsupportedError('no prefs'));
  HomeFixtures({FirebaseAuth? auth}) : auth = auth ?? HomeAuth(HomeUser());
  late final catalog = DashBloc(usecase: GetProductUsecase(catalogRepository));
  late final notifications = NotificationBloc(notificationRepository);
  late final coupons = AvailableCouponCubit(
      getActiveCouponsUseCase:
          GetActiveCouponsUseCase(repository: couponRepository))
    ..loadCoupons();
  late final cart = CartBloc(
      getCartItemsUsecase: GetCartItemsUsecase(cartRepository),
      addToCartUsecase: AddToCartUsecase(cartRepository),
      removeFromCartUsecase: RemoveFromCartUsecase(cartRepository),
      updateCartitemQuantityUsecase:
          UpdateCartitemQuantityUsecase(cartRepository),
      incrementCartItemUsecase: IncrementCartItemUsecase(cartRepository),
      decreamentCartItemUsecase: DecreamentCartItemUsecase(cartRepository),
      clearCartItemUsecase: ClearCartItemUsecase(cartRepository));
  late final wishlist = WishListBloc(
      addToWishListUsecase: AddToWishListUsecase(wishlistRepository),
      deleteFrmWishListUsecase: DeleteFrmWishListUsecase(wishlistRepository),
      getAllWishListUsecase: GetAllWishListUsecase(wishlistRepository),
      wishListToggleUsecase: WishListToggleUsecase(
          AddToWishListUsecase(wishlistRepository),
          DeleteFrmWishListUsecase(wishlistRepository),
          wishlistRepository));
  Future<void> close() async {
    await Future.wait([
      catalog.close(),
      cart.close(),
      wishlist.close(),
      notifications.close(),
      coupons.close(),
      address.close(),
      navigation.close(),
      layout.close()
    ]);
    await Future.wait([
      catalogRepository.updates.close(),
      cartRepository.updates.close(),
      wishlistRepository.updates.close(),
      notificationRepository.updates.close()
    ]);
  }
}

class HomeTestApp extends StatelessWidget {
  final HomeFixtures fixtures;
  final bool dark;
  final double textScale;
  final GlobalKey<NavigatorState>? navigatorKey;
  final Widget? root;
  final List<RouteSettings>? visited;
  const HomeTestApp(
      {super.key,
      required this.fixtures,
      this.dark = false,
      this.textScale = 1,
      this.navigatorKey,
      this.root,
      this.visited});
  Route<dynamic> _route(RouteSettings settings) {
    visited?.add(settings);
    return MaterialPageRoute(
        settings: settings,
        builder: (context) {
          if (settings.name == AppRoutes.navigationBar) {
            return NavigationBarPage(
                tabBuilder: (_, index) => index == 0
                    ? root ?? DashboardPage(auth: fixtures.auth)
                    : Scaffold(
                        body: Center(child: Text('Offline tab $index'))));
          }
          if (settings.name == AppRoutes.notifications) {
            return NotificationsPage(auth: fixtures.auth);
          }
          if (settings.name == AppRoutes.allProduct) {
            return AllProductsPage(
                products: settings.arguments as List<ProductEntities>,
                auth: fixtures.auth);
          }
          if (settings.name == AppRoutes.selectAddress) {
            return Scaffold(
                body: Center(
                    child: TextButton(
                        onPressed: () => Navigator.pop(context, otherAddress),
                        child: const Text('Select fixture Work address'))));
          }
          if (settings.name == AppRoutes.wishList) {
            return Scaffold(
                appBar: AppBar(title: const Text('Offline wishlist')),
                body: BlocBuilder<WishListBloc, WishListState>(
                    builder: (context, state) => Text(
                        state is LoadedWishListState
                            ? state.items.map((item) => item.name).join(', ')
                            : 'No fixture wishlist')));
          }
          return Scaffold(
              appBar: AppBar(title: Text(settings.name ?? 'Offline route')),
              body: Text(settings.arguments is String
                  ? settings.arguments as String
                  : 'Offline destination'));
        });
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: fixtures.catalog),
            BlocProvider.value(value: fixtures.cart),
            BlocProvider.value(value: fixtures.wishlist),
            BlocProvider.value(value: fixtures.notifications),
            BlocProvider.value(value: fixtures.coupons),
            BlocProvider.value(value: fixtures.navigation),
            BlocProvider.value(value: fixtures.layout),
            BlocProvider<AddressBloc>.value(value: fixtures.address),
          ],
          child: MaterialApp(
              navigatorKey: navigatorKey,
              theme: dark ? AppTheme.dark : AppTheme.light,
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(textScale)),
                  child: child!),
              initialRoute: AppRoutes.navigationBar,
              onGenerateInitialRoutes: (name) =>
                  [_route(RouteSettings(name: name))],
              onGenerateRoute: _route));
}
