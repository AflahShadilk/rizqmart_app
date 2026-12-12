import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/domain/entities/auth/signin_user_entities.dart';
import 'package:rizqmart/features/domain/entities/auth/signup_page_entities.dart';
import 'package:rizqmart/features/domain/usecase/auth/signin_usecase.dart';
import 'package:rizqmart/features/domain/usecase/auth/signup_usecase.dart';
import 'package:rizqmart/features/domain/usecase/auth/forgotpass_usecase.dart';
import 'package:rizqmart/features/domain/usecase/auth/google_sign_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signIn/signin_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signUp/signup_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/auth/forgot/forgot_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/auth/google/google_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/pages/auth/login_page.dart';
import 'package:rizqmart/features/presentation/pages/auth/sign_up_page.dart';
import 'package:rizqmart/features/presentation/pages/auth/forgot_password.dart';
import 'package:rizqmart/features/presentation/pages/onboarding/splash_screen.dart';
import 'package:rizqmart/features/presentation/pages/onboarding/welcome1.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';

const fixtureUser = SigninUserEntities(
    userId: 'offline', email: 'test@example.com', password: 'fixture');
const fixtureAccount = SignupPageEntities(
    userId: 'offline', name: 'Test User', email: 'test@example.com');

class TestSigninUsecase implements SigninUsecase {
  int calls = 0;
  String? email;
  String? password;
  Future<Either<Failure, SigninUserEntities>> Function()? response;
  @override
  Future<Either<Failure, SigninUserEntities>> call(
      {required String email, required String password}) {
    calls++;
    this.email = email;
    this.password = password;
    return response?.call() ??
        Future.value(const Left(AuthFailure('Offline sign-in failure')));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class TestSignupUsecase implements SignupUsecase {
  int calls = 0;
  String? password;
  Future<Either<Failure, SignupPageEntities>> Function()? response;
  @override
  Future<Either<Failure, SignupPageEntities>> call(
      {required String name, required String email, required String password}) {
    calls++;
    this.password = password;
    return response?.call() ??
        Future.value(const Left(AuthFailure('Offline registration failure')));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class TestForgotUsecase implements ForgotpassUsecase {
  int calls = 0;
  String? email;
  Future<Either<Failure, void>> Function()? response;
  @override
  Future<Either<Failure, void>> call(String email) {
    calls++;
    this.email = email;
    return response?.call() ??
        Future.value(const Left(NetworkFailure('Offline reset failure')));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class TestGoogleUsecase implements SignInWithGoogle {
  int calls = 0;
  Future<Either<Failure, User?>> Function()? response;
  @override
  Future<Either<Failure, User?>> call() {
    calls++;
    return response?.call() ?? Future.value(const Right(null));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class FixtureGoogleUser implements User {
  @override
  String get uid => 'offline';
  @override
  String? get email => 'test@example.com';
  @override
  String? get displayName => 'Offline user';
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class AuthFixtures {
  final signinUsecase = TestSigninUsecase();
  final signupUsecase = TestSignupUsecase();
  final forgotUsecase = TestForgotUsecase();
  final googleUsecase = TestGoogleUsecase();
  final navigation = NavigationCubit();
  late final signin = SigninBloc(signinUsecase: signinUsecase);
  late final signup = SignupBloc(signupUsecase);
  late final forgot = ForgotBloc(forgotpassUsecase: forgotUsecase);
  late final google = GooogleAuthBloc(signInWithGoogle: googleUsecase);
  Future<void> close() async => Future.wait([
        signin.close(),
        signup.close(),
        forgot.close(),
        google.close(),
        navigation.close(),
      ]);
}

class AuthTestApp extends StatelessWidget {
  final AuthFixtures fixtures;
  final String initialRoute;
  final Future<bool> Function()? restoreSession;
  final Future<bool> Function()? saveCompletion;
  final Future<void> Function()? onAuthenticated;
  final GlobalKey<NavigatorState>? navigatorKey;
  final bool dark;
  final double textScale;
  const AuthTestApp(
      {super.key,
      required this.fixtures,
      this.initialRoute = AppRoutes.login,
      this.restoreSession,
      this.saveCompletion,
      this.onAuthenticated,
      this.navigatorKey,
      this.dark = false,
      this.textScale = 1});

  Route<dynamic> _route(RouteSettings settings) => MaterialPageRoute(
        settings: settings,
        builder: (context) => switch (settings.name) {
          AppRoutes.splash => SplashScreen(
              restoreSession: restoreSession ?? () async => false,
              onAuthenticated: onAuthenticated ?? () async {}),
          AppRoutes.welcome => WelcomeFlow(saveCompletion: saveCompletion),
          AppRoutes.login =>
            LoginPage(onAuthenticated: onAuthenticated ?? () async {}),
          AppRoutes.signUp => const SignUpPage(),
          AppRoutes.forgot => const ForgotPassword(),
          AppRoutes.navigationBar => Scaffold(
                body: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Offline signed-in destination'),
              TextButton(
                  onPressed: () => AppNavigation.showSignIn(context),
                  child: const Text('Test sign out')),
            ]))),
          _ => Scaffold(
              appBar: AppBar(title: Text(settings.name ?? 'Offline route'))),
        },
      );

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: fixtures.navigation),
            BlocProvider.value(value: fixtures.signin),
            BlocProvider.value(value: fixtures.signup),
            BlocProvider.value(value: fixtures.forgot),
            BlocProvider.value(value: fixtures.google),
          ],
          child: MaterialApp(
            navigatorKey: navigatorKey,
            theme: dark ? AppTheme.dark : AppTheme.light,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!),
            initialRoute: initialRoute,
            onGenerateInitialRoutes: (name) =>
                [_route(RouteSettings(name: name))],
            onGenerateRoute: _route,
          ));
}
