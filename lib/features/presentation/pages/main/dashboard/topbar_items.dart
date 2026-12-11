import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/cubits/navigation/navigation_cubit.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_state.dart';
import 'package:rizqmart/features/presentation/bloc/main/address/address_event.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';
import 'package:rizqmart/features/presentation/widgets/search_helper/search_bar.dart';
import 'package:rizqmart/features/presentation/pages/main/dashboard/widgets/notification_button.dart';

class TopBarItems extends StatelessWidget {
  final TextEditingController searchController;
  final Function(String) onSearch;
  const TopBarItems(
      {super.key, required this.searchController, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    final loggedIn = FirebaseAuth.instance.currentUser != null;
    return Material(
      color: context.cs.surface,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              const SizedBox(
                  width: 32,
                  child: Image(
                      image: AssetImage('assets/icons_and_images/carrot.png'))),
              const SizedBox(width: 8),
              Expanded(
                  child: InkWell(
                onTap: () =>
                    context.read<AddressBloc>().add(GetCurrentLocationEvent()),
                child: BlocBuilder<AddressBloc, AddressState>(
                    builder: (context, state) {
                  final location = state is LocationLoadedState
                      ? state.addressName ?? 'Your Location'
                      : state is LocationLoadingState
                          ? 'Locating...'
                          : 'Your Location';
                  return SizedBox(
                      height: 48,
                      child: Row(children: [
                        Icon(Icons.location_on_outlined,
                            color: context.cs.primary),
                        const SizedBox(width: 4),
                        Flexible(
                            child: Text(location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.ts.bodyMedium)),
                      ]));
                }),
              )),
              IconButton(
                tooltip: 'Wishlist',
                icon: const Icon(Icons.favorite_border_outlined),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.wishList),
              ),
              const NotificationButton(),
              loggedIn ? const ProfileButton() : const LoginButton(),
            ]),
          ),
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: SearchField(
                  controller: searchController, onChanged: onSearch)),
        ]),
      ),
    );
  }
}

// ---------------- User Action Widgets ----------------

/// Builds a circular user profile button displaying the avatar or a placeholder icon.
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final photoUrl = currentUser?.photoURL ?? '';

    return GestureDetector(
      onTap: () {
        AppNavigation.openTab(context, NavigationCubit.account);
      },
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: context.cs.secondary,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: context.cs.secondary.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipOval(
          child: photoUrl.isNotEmpty
              ? ProductImage(
                  imageUrl: photoUrl,
                  width: 48,
                  height: 48,
                  borderRadius: BorderRadius.circular(50),
                )
              : Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        context.cs.secondary,
                        context.cs.secondary.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.person,
                      color: context.cs.onSecondary,
                      size: 20,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Builds a quick login button for guest users to sign in.
class LoginButton extends StatelessWidget {
  const LoginButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AppNavigation.showSignIn(context);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: context.cs.primary,
            width: 1.5,
          ),
        ),
        child: Text(
          'Login',
          style: context.ts.labelMedium?.copyWith(
            color: context.cs.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
