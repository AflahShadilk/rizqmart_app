import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_state.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_cubit.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers/account_test_app.dart';

Future<void> pumpAccount(WidgetTester tester, AccountFixtures fixtures,
    {String route = AppRoutes.profile,
    Size size = const Size(420, 1600),
    double textScale = 1,
    bool dark = false}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(AccountTestApp(
      fixtures: fixtures,
      initialRoute: route,
      textScale: textScale,
      dark: dark));
  await accountSettle(tester);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    EditableText.debugDeterministicCursor = true;
  });
  tearDown(() => EditableText.debugDeterministicCursor = false);

  group('theme preference', () {
    test('toggle is saved and restored on the next launch', () async {
      final first = ThemeCubit();
      first.toggleTheme();
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(ThemeCubit.prefsKey), isTrue);
      await first.close();

      final next = ThemeCubit();
      expect(next.state.isDarkMode, isFalse);
      await next.restore();
      expect(next.state.isDarkMode, isTrue);
      await next.close();
    });

    test('a choice made before restore finishes is kept', () async {
      SharedPreferences.setMockInitialValues({ThemeCubit.prefsKey: true});
      final cubit = ThemeCubit();
      final restoring = cubit.restore();
      cubit.toggleTheme();
      await restoring;
      expect(cubit.state.isDarkMode, isTrue);
      await cubit.close();
    });

    testWidgets('settings switch changes the theme', (tester) async {
      final fixtures = AccountFixtures();
      addTearDown(fixtures.close);
      await pumpAccount(tester, fixtures, route: AppRoutes.settings);
      expect(find.text('Saved on this device'), findsOneWidget);
      await tester.tap(find.text('Dark theme'));
      await accountSettle(tester);
      expect(fixtures.theme.state.isDarkMode, isTrue);
      expect(Theme.of(tester.element(find.text('Dark theme'))).brightness,
          Brightness.dark);
    });
  });

  group('account page', () {
    testWidgets('groups real account links and has no dead items',
        (tester) async {
      final fixtures = AccountFixtures();
      addTearDown(fixtures.close);
      await pumpAccount(tester, fixtures);

      expect(find.text('Offline User'), findsOneWidget);
      expect(find.text('offline@example.com'), findsOneWidget);
      expect(find.text('9876543210'), findsOneWidget);
      for (final title in ['Shopping', 'Payments', 'Personal', 'Support']) {
        expect(find.text(title), findsOneWidget);
      }
      for (final item in [
        'My orders',
        'Wishlist',
        'Delivery addresses',
        'Rizq wallet',
        'Saved cards',
        'My details',
        'Notifications',
        'Settings',
        'Help & support',
        'About RizqMart',
      ]) {
        expect(find.text(item), findsOneWidget, reason: item);
      }
      expect(find.text('Promo code'), findsNothing);

      await tester.tap(find.text('Notifications'));
      await accountSettle(tester);
      expect(find.text('Route ${AppRoutes.notifications}'), findsOneWidget);
    });

    testWidgets('load failure offers retry', (tester) async {
      final fixtures = AccountFixtures();
      fixtures.profiles.loadFailure = const NetworkFailure('No connection');
      addTearDown(fixtures.close);
      await pumpAccount(tester, fixtures);
      expect(find.text('Could not load your account'), findsOneWidget);
      fixtures.profiles.loadFailure = null;
      await tester.tap(find.text('Retry'));
      await accountSettle(tester);
      expect(find.text('Offline User'), findsOneWidget);
    });

    testWidgets('log out asks first, then signs out', (tester) async {
      final fixtures = AccountFixtures();
      addTearDown(fixtures.close);
      await pumpAccount(tester, fixtures);
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(find.text('Log out?'), findsOneWidget);
      await tester.tap(find.text('Stay signed in'));
      await tester.pumpAndSettle();
      expect(fixtures.signOutRepo.calls, 0);

      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Log out'));
      await accountSettle(tester);
      expect(fixtures.signOutRepo.calls, 2);
      expect(find.text('Route ${AppRoutes.login}'), findsOneWidget);
    });
  });

  group('edit profile', () {
    Future<void> openEdit(WidgetTester tester, AccountFixtures fixtures) async {
      await pumpAccount(tester, fixtures);
      await tester.tap(find.byTooltip('Edit profile'));
      await accountSettle(tester);
    }

    testWidgets('saves trimmed details and returns to the account',
        (tester) async {
      final fixtures = AccountFixtures();
      addTearDown(fixtures.close);
      await openEdit(tester, fixtures);
      await tester.enterText(
          find.widgetWithText(TextFormField, 'Offline User'), '  New Name  ');
      await tester.tap(find.text('Save Changes'));
      await accountSettle(tester);
      expect(fixtures.profiles.updates.single.name, 'New Name');
      expect(find.text('New Name'), findsOneWidget);
      expect(find.text('Account'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('invalid phone is rejected; failed save keeps the form',
        (tester) async {
      final fixtures = AccountFixtures();
      addTearDown(fixtures.close);
      await openEdit(tester, fixtures);
      await tester.enterText(
          find.widgetWithText(TextFormField, '9876543210'), '12');
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();
      expect(fixtures.profiles.updates, isEmpty);

      await tester.enterText(
          find.widgetWithText(TextFormField, '12'), '9123456780');
      fixtures.profiles.updateFailure = const ServerFailure('Save failed');
      await tester.tap(find.text('Save Changes'));
      await accountSettle(tester);
      expect(find.text('Save failed'), findsOneWidget);
      expect(find.text('Save Changes'), findsOneWidget);
      expect(find.text('9123456780'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
    });

    test('a failed update returns to the last profile', () async {
      final fixtures = AccountFixtures();
      final bloc = fixtures.newProfileBloc();
      bloc.add(const LoadUserProfileEvent(userId: 'offline'));
      await bloc.stream.firstWhere((s) => s is UserProfileLoadedState);
      fixtures.profiles.updateFailure = const ServerFailure('offline');
      final states = <Object>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(UpdateUserProfileEvent(profile: fixtureProfile(phone: '1')));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(states.map((s) => s.runtimeType), [
        UserProfileLoadingState,
        UserProfileErrorState,
        UserProfileLoadedState
      ]);
      expect((bloc.state as UserProfileLoadedState).profile.phoneNumber,
          '9876543210');
      await sub.cancel();
      await bloc.close();
      await fixtures.close();
    });
  });

  group('help and about', () {
    testWidgets('help answers match the app and list real contacts only',
        (tester) async {
      final fixtures = AccountFixtures();
      addTearDown(fixtures.close);
      await pumpAccount(tester, fixtures, route: AppRoutes.help);
      expect(find.text('support@rizqmart.com'), findsOneWidget);
      expect(find.textContaining('+1'), findsNothing);
      expect(find.textContaining('Market Street'), findsNothing);

      await tester.tap(find.text('Which payment methods can I use?'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Cash on delivery, card payments processed'),
          findsOneWidget);
      expect(find.textContaining('PayPal'), findsNothing);

      await tester.tap(find.text('How much is delivery?'));
      await tester.pumpAndSettle();
      expect(find.textContaining('more than ₹150.00'), findsOneWidget);
      expect(find.textContaining('₹40.00 delivery fee'), findsOneWidget);

      await tester.tap(find.text('Help with an order'));
      await accountSettle(tester);
      expect(find.text('Route ${AppRoutes.orders}'), findsOneWidget);
    });

    testWidgets('about has no invented figures', (tester) async {
      final fixtures = AccountFixtures();
      addTearDown(fixtures.close);
      await pumpAccount(tester, fixtures, route: AppRoutes.aboutUs);
      expect(find.text('Who we are'), findsOneWidget);
      expect(find.textContaining('K+'), findsNothing);
      expect(find.textContaining('24/7'), findsNothing);
    });

    for (final dark in [false, true]) {
      testWidgets('account screens fit 320px at 200% text, dark=$dark',
          (tester) async {
        for (final route in [
          AppRoutes.profile,
          AppRoutes.settings,
          AppRoutes.help,
          AppRoutes.aboutUs,
        ]) {
          final fixtures = AccountFixtures();
          addTearDown(fixtures.close);
          await tester.pumpWidget(const SizedBox());
          await pumpAccount(tester, fixtures,
              route: route,
              size: const Size(320, 2400),
              textScale: 2,
              dark: dark);
          expect(tester.takeException(), isNull, reason: route);
        }
      });
    }
  });
}
