import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rizqmart/core/constant/constants.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/domain/entities/auth/signin_user_entities.dart';
import 'package:rizqmart/features/domain/entities/auth/signup_page_entities.dart';
import 'package:rizqmart/features/presentation/pages/auth/login_page.dart';
import 'package:rizqmart/features/presentation/pages/onboarding/welcome1.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'helpers/auth_test_app.dart';

Future<void> fill(WidgetTester tester, int index, String text) async {
  final field = find.byType(TextFormField).at(index);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
}

Future<void> tapAction(WidgetTester tester, String label) async {
  final action = find.text(label).hitTestable();
  if (action.evaluate().isEmpty) await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label).hitTestable());
}

void main() {
  late AuthFixtures fixtures;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    fixtures = AuthFixtures();
  });
  tearDown(() async {
    await fixtures.close();
  });

  for (final signedIn in [false, true]) {
    for (final seen in [false, true]) {
      testWidgets(
          'startup uses real session=$signedIn and seen=$seen, ignoring stale login hint',
          (tester) async {
        SharedPreferences.setMockInitialValues(
            {'welcome': seen, saveKey: !signedIn});
        var notifications = 0;
        await tester.pumpWidget(AuthTestApp(
            fixtures: fixtures,
            initialRoute: AppRoutes.splash,
            restoreSession: () async => signedIn,
            onAuthenticated: () async {
              notifications++;
            }));
        await tester.pumpAndSettle();
        expect(
            find.text(signedIn
                ? 'Offline signed-in destination'
                : seen
                    ? 'Welcome back'
                    : 'Fresh groceries, made simple'),
            findsOneWidget);
        expect(notifications, signedIn ? 1 : 0);
      });
    }
  }

  testWidgets(
      'startup failure is retryable and disposal ignores late session results',
      (tester) async {
    var attempts = 0;
    await tester.pumpWidget(AuthTestApp(
        fixtures: fixtures,
        initialRoute: AppRoutes.splash,
        restoreSession: () async {
          if (++attempts == 1) throw StateError('Offline');
          return false;
        }));
    await tester.pumpAndSettle();
    expect(find.text('Unable to start Rizq Mart'), findsOneWidget);
    await tapAction(tester, 'Try again');
    await tester.pumpAndSettle();
    expect(find.text('Fresh groceries, made simple'), findsOneWidget);
    final pending = Completer<bool>();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(AuthTestApp(
        fixtures: fixtures,
        initialRoute: AppRoutes.splash,
        restoreSession: () => pending.future));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    pending.complete(true);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('initial notification opens above the installed signed-in route',
      (tester) async {
    final key = GlobalKey<NavigatorState>();
    await tester.pumpWidget(AuthTestApp(
        fixtures: fixtures,
        initialRoute: AppRoutes.splash,
        navigatorKey: key,
        restoreSession: () async => true,
        onAuthenticated: () async {
          key.currentState!.pushNamed('/initial-chat');
        }));
    await tester.pumpAndSettle();
    expect(find.text('/initial-chat'), findsOneWidget);
    key.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('Offline signed-in destination'), findsOneWidget);
    expect(await key.currentState!.maybePop(), isFalse);
  });

  testWidgets('three onboarding slides persist completion only on Get started',
      (tester) async {
    await tester.pumpWidget(
        AuthTestApp(fixtures: fixtures, initialRoute: AppRoutes.welcome));
    await tapAction(tester, 'Next');
    await tester.pumpAndSettle();
    expect(find.text('Shop your way'), findsOneWidget);
    await tapAction(tester, 'Next');
    await tester.pumpAndSettle();
    expect(find.text('Meet Rizq AI'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getBool('welcome'), isNull);
    await tapAction(tester, 'Get started');
    await tester.pumpAndSettle();
    expect((await SharedPreferences.getInstance()).getBool('welcome'), isTrue);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets(
      'Skip completes onboarding and failed persistence can retry without double save',
      (tester) async {
    final pending = Completer<bool>();
    var calls = 0;
    var failed = false;
    await tester.pumpWidget(AuthTestApp(
        fixtures: fixtures,
        initialRoute: AppRoutes.welcome,
        saveCompletion: () {
          calls++;
          return failed ? Future.value(true) : pending.future;
        }));
    await tapAction(tester, 'Skip');
    await tapAction(tester, 'Skip');
    await tester.pump();
    expect(calls, 1);
    pending.complete(false);
    await tester.pumpAndSettle();
    expect(find.text('Unable to save your progress. Please try again.'),
        findsOneWidget);
    failed = true;
    await tapAction(tester, 'Skip');
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets(
      'sign-in validates locally and keeps passwords unchanged while pending and after error',
      (tester) async {
    final pending = Completer<Either<Failure, SigninUserEntities>>();
    addTearDown(() {
      if (!pending.isCompleted) pending.complete(const Left(AuthFailure()));
    });
    fixtures.signinUsecase.response = () => pending.future;
    await tester.pumpWidget(AuthTestApp(fixtures: fixtures));
    await tapAction(tester, 'Sign in');
    await tester.pumpAndSettle();
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
    expect(fixtures.signinUsecase.calls, 0);
    await fill(tester, 0, ' shop+test@example.technology ');
    await fill(tester, 1, ' x ');
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(
        tester
            .widget<EditableText>(find.byType(EditableText).at(1))
            .obscureText,
        isFalse);
    await tapAction(tester, 'Sign in');
    await tapAction(tester, 'Sign in');
    await tester.pump();
    expect(fixtures.signinUsecase.calls, 1);
    expect(fixtures.signinUsecase.email, 'shop+test@example.technology');
    expect(fixtures.signinUsecase.password, ' x ');
    expect(
        tester.widget<TextFormField>(find.byType(TextFormField).first).enabled,
        isFalse);
    expect(tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
        isNull);
    pending.complete(const Left(AuthFailure('Check your credentials')));
    await tester.pumpAndSettle();
    expect(find.text('Check your credentials'), findsOneWidget);
    expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).at(1))
            .controller!
            .text,
        ' x ');
  });

  testWidgets(
      'keyboard sign-in success clears auth routes and delivers notification once',
      (tester) async {
    fixtures.signinUsecase.response = () async => const Right(fixtureUser);
    final key = GlobalKey<NavigatorState>();
    var ready = 0;
    await tester.pumpWidget(AuthTestApp(
        fixtures: fixtures,
        navigatorKey: key,
        onAuthenticated: () async {
          ready++;
        }));
    await fill(tester, 0, 'test@example.com');
    await fill(tester, 1, 'short');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(fixtures.signinUsecase.calls, 1);
    expect(find.text('Offline signed-in destination'), findsOneWidget);
    expect(find.byType(LoginPage, skipOffstage: false), findsNothing);
    expect(await key.currentState!.maybePop(), isFalse);
    expect(ready, 1);
    expect((await SharedPreferences.getInstance()).getBool(saveKey), isTrue);
  });

  for (final outcome in ['cancel', 'failure', 'success']) {
    testWidgets(
        'Google $outcome has safe feedback and prevents cross-method submissions',
        (tester) async {
      final pending = Completer<Either<Failure, User?>>();
      addTearDown(() {
        if (!pending.isCompleted) pending.complete(const Right(null));
      });
      fixtures.googleUsecase.response = () => pending.future;
      await tester.pumpWidget(AuthTestApp(fixtures: fixtures));
      await tapAction(tester, 'Continue with Google');
      await tapAction(tester, 'Continue with Google');
      await tester.pump();
      expect(fixtures.googleUsecase.calls, 1);
      expect(
          tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
          isNull);
      pending.complete(outcome == 'success'
          ? Right(FixtureGoogleUser())
          : outcome == 'failure'
              ? const Left(NetworkFailure('Try Google again'))
              : const Right(null));
      await tester.pumpAndSettle();
      expect(
          find.text(outcome == 'success'
              ? 'Offline signed-in destination'
              : outcome == 'failure'
                  ? 'Try Google again'
                  : 'Google sign-in was cancelled. You can try again.'),
          findsOneWidget);
      if (outcome != 'success') {
        expect(
            tester
                .widget<OutlinedButton>(find.byType(OutlinedButton))
                .onPressed,
            isNotNull);
      }
    });
  }

  testWidgets(
      'returning from reset keeps the existing sign-in form and one login route',
      (tester) async {
    await tester.pumpWidget(AuthTestApp(fixtures: fixtures));
    await fill(tester, 0, 'test@example.com');
    await tapAction(tester, 'Forgot password?');
    await tester.pumpAndSettle();
    await tapAction(tester, 'Back to sign in');
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage, skipOffstage: false), findsOneWidget);
    expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField).first)
            .controller!
            .text,
        'test@example.com');
  });

  testWidgets(
      'signup checks matching passwords inline, blocks duplicates and waits for user after success',
      (tester) async {
    final pending = Completer<Either<Failure, SignupPageEntities>>();
    addTearDown(() {
      if (!pending.isCompleted) pending.complete(const Left(AuthFailure()));
    });
    fixtures.signupUsecase.response = () => pending.future;
    await tester.pumpWidget(
        AuthTestApp(fixtures: fixtures, initialRoute: AppRoutes.signUp));
    await fill(tester, 0, 'Test User');
    await fill(tester, 1, 'test@example.com');
    await fill(tester, 2, ' Strong1! ');
    await fill(tester, 3, 'Different1!');
    await tapAction(tester, 'Create account');
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(fixtures.signupUsecase.calls, 0);
    await fill(tester, 3, ' Strong1! ');
    await tapAction(tester, 'Create account');
    await tapAction(tester, 'Create account');
    await tester.pump();
    expect(fixtures.signupUsecase.calls, 1);
    expect(fixtures.signupUsecase.password, ' Strong1! ');
    pending.complete(const Right(fixtureAccount));
    await tester.pumpAndSettle();
    expect(find.text('Account created'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Account created'), findsOneWidget);
    await tapAction(tester, 'Continue to sign in');
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('registration failure retains form and can retry',
      (tester) async {
    await tester.pumpWidget(
        AuthTestApp(fixtures: fixtures, initialRoute: AppRoutes.signUp));
    await fill(tester, 0, 'Test User');
    await fill(tester, 1, 'test@example.com');
    await fill(tester, 2, 'Strong1!');
    await fill(tester, 3, 'Strong1!');
    await tapAction(tester, 'Create account');
    await tester.pumpAndSettle();
    expect(find.text('Offline registration failure'), findsOneWidget);
    fixtures.signupUsecase.response = () async => const Right(fixtureAccount);
    await tapAction(tester, 'Create account');
    await tester.pumpAndSettle();
    expect(find.text('Account created'), findsOneWidget);
    expect(fixtures.signupUsecase.calls, 2);
  });

  testWidgets(
      'reset validates, retries an error and shows a deliberate success state',
      (tester) async {
    await tester.pumpWidget(
        AuthTestApp(fixtures: fixtures, initialRoute: AppRoutes.forgot));
    await tapAction(tester, 'Send reset link');
    await tester.pumpAndSettle();
    expect(find.text('Email is required'), findsOneWidget);
    expect(fixtures.forgotUsecase.calls, 0);
    await fill(tester, 0, 'test@example.com');
    await tapAction(tester, 'Send reset link');
    await tester.pumpAndSettle();
    expect(find.text('Offline reset failure'), findsOneWidget);
    final pending = Completer<Either<Failure, void>>();
    addTearDown(() {
      if (!pending.isCompleted) pending.complete(const Right(null));
    });
    fixtures.forgotUsecase.response = () => pending.future;
    await tapAction(tester, 'Send reset link');
    await tapAction(tester, 'Send reset link');
    await tester.pump();
    expect(fixtures.forgotUsecase.calls, 2);
    pending.complete(const Right(null));
    await tester.pumpAndSettle();
    expect(find.text('Check your inbox'), findsOneWidget);
    await tapAction(tester, 'Back to sign in');
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('onboarding page changes respect reduced motion', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: const WelcomeFlow()))));
    await tapAction(tester, 'Next');
    await tester.pumpAndSettle();
    expect(find.text('Shop your way'), findsOneWidget);
    await tapAction(tester, 'Next');
    await tester.pumpAndSettle();
    expect(find.text('Meet Rizq AI'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final dark in [false, true]) {
    for (final route in [
      AppRoutes.login,
      AppRoutes.signUp,
      AppRoutes.forgot,
      AppRoutes.welcome
    ]) {
      testWidgets('320px 200% text and keyboard fit route=$route dark=$dark',
          (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 640);
        tester.view.viewInsets = const FakeViewPadding(bottom: 240);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpWidget(AuthTestApp(
            fixtures: fixtures, initialRoute: route, dark: dark, textScale: 2));
        await tester.pumpAndSettle();
        final label = route == AppRoutes.login
            ? 'Sign in'
            : route == AppRoutes.signUp
                ? 'Create account'
                : route == AppRoutes.forgot
                    ? 'Send reset link'
                    : 'Next';
        await tester.ensureVisible(find.text(label).last);
        await tester.pumpAndSettle();
        expect(find.text(label).hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
