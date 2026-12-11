import 'package:dartz/dartz.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/domain/entities/main/user_profile_entities.dart';
import 'package:rizqmart/features/domain/repositories/auth/google_repository.dart';
import 'package:rizqmart/features/domain/repositories/auth/signin_authrepository.dart';
import 'package:rizqmart/features/domain/repositories/main/user_profile_repository.dart';
import 'package:rizqmart/features/domain/usecase/auth/signout_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/userprofile/delete_profile_photo_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/userprofile/get_user_profile_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/userprofile/update_profile_usecase.dart';
import 'package:rizqmart/features/domain/usecase/main/userprofile/upload_profile_photo_usecase.dart';
import 'package:rizqmart/features/presentation/bloc/auth/signout/sign_out_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_state.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/edit_user_details_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/about_us_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/help_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/settings_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/profile_page.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'home_test_app.dart';

UserProfileEntities fixtureProfile({String phone = '9876543210'}) =>
    UserProfileEntities(
        userId: 'offline',
        name: 'Offline User',
        email: 'offline@example.com',
        phoneNumber: phone,
        updatedAt: DateTime(2026));

class ProfileRepositoryFixture implements UserProfileRepository {
  UserProfileEntities profile = fixtureProfile();
  Failure? loadFailure;
  Failure? updateFailure;
  final updates = <UserProfileEntities>[];

  @override
  Future<Either<Failure, UserProfileEntities>> getUserProfile(
          String userId) async =>
      loadFailure != null ? Left(loadFailure!) : Right(profile);

  @override
  Future<Either<Failure, UserProfileEntities>> updateProfile(
      UserProfileEntities profile) async {
    if (updateFailure != null) return Left(updateFailure!);
    updates.add(profile);
    this.profile = profile;
    return Right(profile);
  }

  @override
  Future<Either<Failure, String>> uploadProfilePhoto(
          String userId, FilePickerResult file) async =>
      const Right('');

  @override
  Future<Either<Failure, void>> deleteProfilePhoto(String userId) async =>
      const Right(null);
}

class SignOutFixture implements SigninAuthrepository, AuthRepository {
  int calls = 0;
  @override
  Future<Either<Failure, void>> signOut() async {
    calls++;
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class AccountFixtures {
  final profiles = ProfileRepositoryFixture();
  final signOutRepo = SignOutFixture();
  final auth = HomeAuth(HomeUser());
  final theme = ThemeCubit();
  final navigation = NavigationCubit();
  late final signOut =
      SignOutBloc(signoutUsecase: SignoutUsecase(signOutRepo, signOutRepo));

  UserProfileBloc newProfileBloc() => UserProfileBloc(
      getUserProfileUsecase: GetUserProfileUsecase(profiles),
      uploadProfilePhotoUsecase: UploadProfilePhotoUsecase(profiles),
      updateProfileUsecase: UpdateProfileUsecase(profiles),
      deleteProfilePhotoUsecase: DeleteProfilePhotoUsecase(profiles));

  Future<void> close() =>
      Future.wait([theme.close(), navigation.close(), signOut.close()]);
}

class AccountTestApp extends StatelessWidget {
  final AccountFixtures fixtures;
  final String initialRoute;
  final double textScale;
  final bool dark;
  const AccountTestApp(
      {super.key,
      required this.fixtures,
      this.initialRoute = AppRoutes.profile,
      this.textScale = 1,
      this.dark = false});

  Route<dynamic> _route(RouteSettings settings) => MaterialPageRoute(
      settings: settings,
      builder: (context) {
        switch (settings.name) {
          case AppRoutes.profile:
            return ProfilePage(
                auth: fixtures.auth, createBloc: fixtures.newProfileBloc);
          case AppRoutes.editProfileDetails:
            return EditUserDetailsPage(
                profileBloc: settings.arguments as UserProfileBloc);
          case AppRoutes.settings:
            return const SettingsPage();
          case AppRoutes.help:
            return const HelpPage();
          case AppRoutes.aboutUs:
            return const AboutUsPage();
        }
        return Scaffold(appBar: AppBar(title: Text('Route ${settings.name}')));
      });

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: fixtures.theme),
          BlocProvider.value(value: fixtures.navigation),
          BlocProvider.value(value: fixtures.signOut),
        ],
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, theme) => MaterialApp(
            theme: dark || theme.isDarkMode ? AppTheme.dark : AppTheme.light,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!),
            onGenerateInitialRoutes: (_) => [
              _route(const RouteSettings(name: '/root')),
              _route(RouteSettings(name: initialRoute)),
            ],
            onGenerateRoute: _route,
          ),
        ),
      );
}

Future<void> accountSettle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}
