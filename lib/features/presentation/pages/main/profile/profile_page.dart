import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/di/register.dart';
import 'package:rizqmart/features/domain/entities/main/user_profile_entities.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_state.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/widget/profile_header.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/widget/profile_logout_button.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/widget/profile_options_list.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';

/// Account tab: profile summary and grouped account, payment and support
/// links. Guests are asked to sign in.
class ProfilePage extends StatefulWidget {
  final FirebaseAuth? auth;

  /// Builds the profile Bloc; defaults to the app's registered use cases.
  final UserProfileBloc Function()? createBloc;

  const ProfilePage({super.key, this.auth, this.createBloc});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserProfileBloc? _bloc;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _userId = (widget.auth ?? FirebaseAuth.instance).currentUser?.uid;
    if (_userId == null || _userId!.isEmpty) return;
    _bloc = (widget.createBloc ??
        () => UserProfileBloc(
              getUserProfileUsecase: sl(),
              uploadProfilePhotoUsecase: sl(),
              updateProfileUsecase: sl(),
              deleteProfilePhotoUsecase: sl(),
            ))()
      ..add(LoadUserProfileEvent(userId: _userId!));
  }

  @override
  void dispose() {
    _bloc?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = _bloc;
    if (bloc == null) {
      return Scaffold(
        body: SafeArea(
          child: AppStateView(
            icon: Icons.person_outline,
            title: 'Sign in to your account',
            message: 'Sign in to manage your orders and profile.',
            actionLabel: 'Sign in',
            onAction: () => AppNavigation.showSignIn(context),
          ),
        ),
      );
    }
    return BlocProvider.value(
      value: bloc,
      child: Scaffold(
        appBar: AppBar(title: const Text('Account')),
        body: BlocBuilder<UserProfileBloc, UserProfileState>(
          builder: (context, state) => switch (state) {
            UserProfileLoadedState(:final profile) =>
              _AccountContent(profile: profile, bloc: bloc),
            UserProfileErrorState(:final message) => AppStateView(
                icon: Icons.cloud_off_outlined,
                title: 'Could not load your account',
                message: message,
                actionLabel: 'Retry',
                onAction: () =>
                    bloc.add(LoadUserProfileEvent(userId: _userId!)),
                isError: true,
              ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}

class _AccountContent extends StatelessWidget {
  final UserProfileEntities profile;
  final UserProfileBloc bloc;

  const _AccountContent({required this.profile, required this.bloc});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: context.pagePadding,
      children: [
        Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.contentMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileHeader(
                  profile: profile,
                  onEdit: () => Navigator.pushNamed(
                      context, AppRoutes.editProfileDetails,
                      arguments: bloc),
                ),
                ProfileOptionsList(profileBloc: bloc, userId: profile.userId),
                const SizedBox(height: AppSpacing.xl),
                const ProfileLogoutButton(),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
