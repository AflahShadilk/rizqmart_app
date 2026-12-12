import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/domain/entities/main/coupon_entity.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/wishlist/wish_list_state.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_event.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_state.dart';
import 'package:rizqmart/features/presentation/cubits/coupon/coupon_state.dart';
import 'helpers/home_test_app.dart';

Future<void> settleEvents() async {
  for (var i = 0; i < 8; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late HomeFixtures fixtures;
  setUp(() => fixtures = HomeFixtures());
  tearDown(() => fixtures.close());

  test('catalog reload replaces its subscription and rejects stale results',
      () async {
    final bloc = fixtures.catalog;
    bloc.add(const LoadingProductsEvent());
    await settleEvents();
    expect(bloc.state, isA<LoadedProductState>());
    bloc.add(const LoadingProductsEvent());
    await settleEvents();
    expect(bloc.state, isA<LoadedProductState>());
    expect(fixtures.catalogRepository.subscriptions, 2);
    expect(fixtures.catalogRepository.cancellations, 1);
    bloc.add(const LoadedProductEvent([], generation: 1));
    await settleEvents();
    expect((bloc.state as LoadedProductState).products, hasLength(2));
    bloc.add(const ResetDashboardEvent());
    await settleEvents();
    expect(bloc.state, isA<DashInitialState>());
    expect(fixtures.catalogRepository.cancellations, 2);
  });

  test('catalog stream errors recover on retry', () async {
    fixtures.catalog.add(const LoadingProductsEvent());
    await settleEvents();
    fixtures.catalogRepository.updates.addError(StateError('offline'));
    await settleEvents();
    expect(fixtures.catalog.state, isA<FailureLoadingProductState>());
    fixtures.catalog.add(const LoadingProductsEvent());
    await settleEvents();
    expect(fixtures.catalog.state, isA<LoadedProductState>());
  });

  test('notifications preserve data after stream failure and retry', () async {
    final bloc = fixtures.notifications;
    bloc.add(const LoadNotificationsEvent('offline'));
    await settleEvents();
    fixtures.notificationRepository.updates
        .add(const Left(NetworkFailure('Offline')));
    await settleEvents();
    expect((bloc.state as NotificationLoadedState).notifications, hasLength(1));
    expect((bloc.state as NotificationLoadedState).message, 'Offline');
    bloc.add(const LoadNotificationsEvent('offline'));
    await settleEvents();
    expect((bloc.state as NotificationLoadedState).message, isNull);
    expect(fixtures.notificationRepository.cancellations, 1);
  });

  test(
      'notification writes are confirmed, deduplicated and limited to active user',
      () async {
    final bloc = fixtures.notifications;
    bloc.add(const LoadNotificationsEvent('offline'));
    await settleEvents();
    final response = Completer<Either<Failure, void>>();
    fixtures.notificationRepository.writeResponse = () => response.future;
    bloc.add(const MarkAllAsReadEvent('other'));
    bloc.add(const MarkAllAsReadEvent('offline'));
    bloc.add(const ClearAllNotificationsEvent('offline'));
    await settleEvents();
    expect(fixtures.notificationRepository.writes, 1);
    expect((bloc.state as NotificationLoadedState).unreadCount, 1);
    expect((bloc.state as NotificationLoadedState).isUpdating, isTrue);
    response.complete(const Left(NetworkFailure('Read failed')));
    await settleEvents();
    expect((bloc.state as NotificationLoadedState).unreadCount, 1);
    expect((bloc.state as NotificationLoadedState).message, 'Read failed');
    fixtures.notificationRepository.writeResponse = null;
    bloc.add(const MarkAllAsReadEvent('offline'));
    await settleEvents();
    expect((bloc.state as NotificationLoadedState).unreadCount, 0);
  });

  test('notification session reset cancels stream and rejects old callbacks',
      () async {
    final bloc = fixtures.notifications;
    bloc.add(const LoadNotificationsEvent('offline'));
    await settleEvents();
    bloc.add(const ResetNotificationsEvent());
    await settleEvents();
    bloc.add(NotificationsUpdatedEvent([homeNotification()], generation: 1));
    bloc.add(const ClearAllNotificationsEvent('offline'));
    await settleEvents();
    expect(bloc.state, isA<NotificationInitialState>());
    expect(bloc.userId, isNull);
    expect(fixtures.notificationRepository.cancellations, 1);
    expect(fixtures.notificationRepository.writes, 0);
  });

  test(
      'wishlist reload retains one stream and reset does not delete saved items',
      () async {
    final bloc = fixtures.wishlist;
    bloc.add(GetAllWishListEvent());
    await settleEvents();
    bloc.add(ToggleWishListEvent('rice_variant_0', 'Rice', 'Fixture',
        homeProduct.variantDetails, 0, 'offline'));
    await settleEvents();
    expect((bloc.state as LoadedWishListState).items, hasLength(1));
    bloc.add(GetAllWishListEvent());
    await settleEvents();
    expect(fixtures.wishlistRepository.subscriptions, 2);
    expect(fixtures.wishlistRepository.cancellations, 1);
    bloc.add(ResetWishListEvent());
    await settleEvents();
    bloc.add(WishListStreamEvent(1, items: []));
    await settleEvents();
    expect(bloc.state, isA<InitializeWishListState>());
    expect(fixtures.wishlistRepository.items, hasLength(1));
  });

  test('wishlist mutation failure retains confirmed items', () async {
    final bloc = fixtures.wishlist;
    bloc.add(GetAllWishListEvent());
    await settleEvents();
    fixtures.wishlistRepository.failWrites = true;
    final failures = <WishListState>[];
    final subscription = bloc.stream.listen(failures.add);
    bloc.add(ToggleWishListEvent('rice_variant_0', 'Rice', 'Fixture',
        homeProduct.variantDetails, 0, 'offline'));
    await settleEvents();
    expect(failures.whereType<FailureWishListState>(), hasLength(1));
    expect((bloc.state as LoadedWishListState).items, isEmpty);
    await subscription.cancel();
  });

  test('coupon request prevents duplicates and can retry an exception',
      () async {
    final response = Completer<Either<Failure, List<CouponEntity>>>();
    fixtures.couponRepository.response = () => response.future;
    final cubit = fixtures.coupons;
    await cubit.loadCoupons();
    expect(fixtures.couponRepository.calls, 1);
    response.completeError(StateError('offline'));
    await settleEvents();
    expect(cubit.state, isA<AvailableCouponError>());
    fixtures.couponRepository.response = null;
    await cubit.loadCoupons();
    expect(cubit.state, isA<AvailableCouponLoaded>());
    expect(fixtures.couponRepository.calls, 2);
  });
}
