import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'package:rizqmart/di/register.dart';
import 'package:rizqmart/features/presentation/cubits/profile/dob/date_of_birth_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/profile/gender/gender_cubit.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_event.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_state.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/widget/profile_header.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/widget/profile_logout_button.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/widget/profile_options_list.dart';
import 'package:rizqmart/features/presentation/widgets/extensions/sized_box.dart';
import 'package:rizqmart/features/presentation/widgets/common/show_toast_actions.dart';

// ---------------- Profile Page ----------------

/// The primary user account screen displaying the profile summary and a menu of account-related settings.
class ProfilePage extends StatefulWidget {
  final FirebaseAuth? auth;
  const ProfilePage({super.key, this.auth});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // ---------------- Variables ----------------

  UserProfileBloc? profileBloc;
  bool _isGuest = false;

  // ---------------- Init State ----------------

  @override
  void initState() {
    super.initState();
    initializeProfileBloc();
  }

  // ---------------- Helper Methods ----------------

  void initializeProfileBloc() {
    try {
      final userId = (widget.auth ?? FirebaseAuth.instance).currentUser?.uid;

      if (userId == null || userId.isEmpty) {
        _isGuest = true;
        return;
      }

      profileBloc = UserProfileBloc(
        getUserProfileUsecase: sl(),
        uploadProfilePhotoUsecase: sl(),
        updateProfileUsecase: sl(),
        deleteProfilePhotoUsecase: sl(),
      );

      profileBloc!.add(LoadUserProfileEvent(userId: userId));
    } catch (e) {
      profileBloc?.close();
      profileBloc = null;
    }
  }

  // ---------------- Dispose ----------------

  @override
  void dispose() {
    profileBloc?.close();
    super.dispose();
  }

  // ---------------- Build Method ----------------

  @override
  Widget build(BuildContext context) {
    final bloc = profileBloc;
    if (bloc == null) {
      return Scaffold(
          body: SafeArea(
              child: AppStateView(
        icon: Icons.person_outline,
        title: _isGuest
            ? 'Sign in to your account'
            : 'Unable to load your account',
        message: _isGuest
            ? 'Sign in to manage your orders and profile.'
            : 'Please try loading your account again.',
        actionLabel: _isGuest ? 'Sign in' : 'Try again',
        onAction: () {
          if (_isGuest) {
            AppNavigation.showSignIn(context);
          } else {
            setState(initializeProfileBloc);
          }
        },
      )));
    }
    return BlocProvider.value(
      value: bloc,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => DateOfBirthCubit(null),
          ),
          BlocProvider(
            create: (context) => GenderCubit(null),
          ),
        ],
        child: Scaffold(
          backgroundColor: context.cs.surface,
          body: BlocConsumer<UserProfileBloc, UserProfileState>(
            listener: (context, state) {
              if (state is UserProfileErrorState) {
                showToast(context, state.message);
              }
            },
            builder: (context, state) {
              return switch (state) {
                UserProfileLoadingState() => const Center(
                    child: CircularProgressIndicator(),
                  ),
                UserProfileLoadedState() => _buildProfileContent(
                    context,
                    state.profile,
                  ),
                _ => Center(
                    child: Text(
                      'Unable to load profile',
                      style: context.ts.bodyLarge,
                    ),
                  ),
              };
            },
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, dynamic profile) {
    final size = MediaQuery.of(context).size;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ---------------- Profile Header ----------------
            ProfileHeader(
              photoUrl: profile.photoUrl ?? '',
              name: profile.name,
              email: profile.email,
            ),
            32.h,
            // ---------------- Profile Options List ----------------
            Expanded(
              child: ProfileOptionsList(profileBloc: profileBloc!),
            ),
            // ---------------- Logout Button ----------------
            SizedBox(
              width: size.width * 0.9,
              child: const ProfileLogoutButton(),
            )
          ],
        ),
      ),
    );
  }
}
