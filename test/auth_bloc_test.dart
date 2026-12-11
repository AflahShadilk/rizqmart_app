import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/domain/entities/auth/signin_user_entities.dart';
import 'package:rizqmart/features/domain/entities/auth/signup_page_entities.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signIn/signin_event.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signIn/signin_state.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signUp/signup_event.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signUp/signup_state.dart';
import 'package:rizqmart/features/presentation/bloc/auth/forgot/forgot_event.dart';
import 'package:rizqmart/features/presentation/bloc/auth/forgot/forgot_state.dart';
import 'package:rizqmart/features/presentation/bloc/auth/google/google_event.dart';
import 'package:rizqmart/features/presentation/bloc/auth/google/google.state.dart';
import 'helpers/auth_test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AuthFixtures fixtures;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    fixtures = AuthFixtures();
  });
  tearDown(() async {
    await fixtures.close();
  });

  test('email Bloc ignores concurrent submissions before success', () async {
    final pending = Completer<Either<Failure, SigninUserEntities>>();
    fixtures.signinUsecase.response = () => pending.future;
    final done = fixtures.signin.stream
        .firstWhere((state) => state is SignInSuccessState);
    final event =
        SignInSubmittedEvent(emailId: 'test@example.com', password: ' raw ');
    fixtures.signin.add(event);
    fixtures.signin.add(event);
    await Future<void>.delayed(Duration.zero);
    expect(fixtures.signinUsecase.calls, 1);
    pending.complete(const Right(fixtureUser));
    await done;
    expect(fixtures.signinUsecase.password, ' raw ');
  });

  test('Google Bloc ignores concurrent requests and handles typed cancellation',
      () async {
    final pending = Completer<Either<Failure, User?>>();
    fixtures.googleUsecase.response = () => pending.future;
    final done = fixtures.google.stream
        .firstWhere((state) => state is GooogleAuthFailure);
    fixtures.google.add(SignInWithGoogleEvent());
    fixtures.google.add(SignInWithGoogleEvent());
    await Future<void>.delayed(Duration.zero);
    expect(fixtures.googleUsecase.calls, 1);
    pending.complete(const Left(GoogleSignInCancelled()));
    expect((await done as GooogleAuthFailure).message, contains('cancelled'));
  });

  test('signup Bloc deduplicates and independently rejects password mismatch',
      () async {
    final pending = Completer<Either<Failure, SignupPageEntities>>();
    fixtures.signupUsecase.response = () => pending.future;
    final done =
        fixtures.signup.stream.firstWhere((state) => state is SignUpSuccess);
    final event = SignupSubmitted(
        name: 'Test User',
        email: 'test@example.com',
        password: 'Strong1!',
        conformPass: 'Strong1!');
    fixtures.signup.add(event);
    fixtures.signup.add(event);
    await Future<void>.delayed(Duration.zero);
    expect(fixtures.signupUsecase.calls, 1);
    pending.complete(const Right(fixtureAccount));
    await done;
    final mismatch =
        fixtures.signup.stream.firstWhere((state) => state is SignupFailure);
    fixtures.signup.add(SignupSubmitted(
        name: 'Test User',
        email: 'test@example.com',
        password: 'Strong1!',
        conformPass: 'Different1!'));
    await mismatch;
    expect(fixtures.signupUsecase.calls, 1);
  });

  test('reset Bloc makes only one pending request', () async {
    final pending = Completer<Either<Failure, void>>();
    fixtures.forgotUsecase.response = () => pending.future;
    final done =
        fixtures.forgot.stream.firstWhere((state) => state is ForgotSuccess);
    fixtures.forgot.add(ForgotSubmitted('test@example.com'));
    fixtures.forgot.add(ForgotSubmitted('test@example.com'));
    await Future<void>.delayed(Duration.zero);
    expect(fixtures.forgotUsecase.calls, 1);
    pending.complete(const Right(null));
    await done;
  });

  test(
      'unexpected use-case exceptions end loading for all four auth operations',
      () async {
    fixtures.signinUsecase.response =
        () async => throw StateError('Offline fixture');
    fixtures.signupUsecase.response =
        () async => throw StateError('Offline fixture');
    fixtures.googleUsecase.response =
        () async => throw StateError('Offline fixture');
    fixtures.forgotUsecase.response =
        () async => throw StateError('Offline fixture');
    final results = Future.wait([
      fixtures.signin.stream.firstWhere((state) => state is SignInFailureState),
      fixtures.signup.stream.firstWhere((state) => state is SignupFailure),
      fixtures.google.stream.firstWhere((state) => state is GooogleAuthFailure),
      fixtures.forgot.stream.firstWhere((state) => state is ForgotFailure),
    ]);
    fixtures.signin.add(
        SignInSubmittedEvent(emailId: 'test@example.com', password: 'test'));
    fixtures.signup.add(SignupSubmitted(
        name: 'Test User',
        email: 'test@example.com',
        password: 'Strong1!',
        conformPass: 'Strong1!'));
    fixtures.google.add(SignInWithGoogleEvent());
    fixtures.forgot.add(ForgotSubmitted('test@example.com'));
    expect(await results, hasLength(4));
  });
}
