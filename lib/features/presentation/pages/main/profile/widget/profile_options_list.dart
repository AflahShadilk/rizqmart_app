import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/bloc/main/profile/user_profile_bloc.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/widget/profile_menu_item.dart';
import 'package:rizqmart/features/presentation/pages/main/wallet/wallet_screen.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';

/// Account menu grouped by shopping, payments, personal and support.
class ProfileOptionsList extends StatelessWidget {
  final UserProfileBloc profileBloc;
  final String userId;

  const ProfileOptionsList(
      {super.key, required this.profileBloc, required this.userId});

  @override
  Widget build(BuildContext context) {
    void open(String route, [Object? arguments]) =>
        Navigator.pushNamed(context, route, arguments: arguments);

    return Column(
      children: [
        ProfileMenuGroup(title: 'Shopping', children: [
          ProfileMenuItem(
              icon: Icons.receipt_long_outlined,
              title: 'My orders',
              subtitle: 'Track, cancel or get help with an order',
              onTap: () => open(AppRoutes.orders)),
          ProfileMenuItem(
              icon: Icons.favorite_border,
              title: 'Wishlist',
              onTap: () => open(AppRoutes.wishList)),
          ProfileMenuItem(
              icon: Icons.location_on_outlined,
              title: 'Delivery addresses',
              onTap: () => open(AppRoutes.userAddress, userId)),
        ]),
        ProfileMenuGroup(title: 'Payments', children: [
          ProfileMenuItem(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Rizq wallet',
              subtitle: 'Balance, refunds and withdrawals',
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => WalletScreen(userId: userId)))),
          ProfileMenuItem(
              icon: Icons.credit_card_outlined,
              title: 'Saved cards',
              onTap: () => open(AppRoutes.savedCards)),
        ]),
        ProfileMenuGroup(title: 'Personal', children: [
          ProfileMenuItem(
              icon: Icons.person_outline,
              title: 'My details',
              onTap: () => open(AppRoutes.profileDetails, profileBloc)),
          ProfileMenuItem(
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              onTap: () => open(AppRoutes.notifications)),
          ProfileMenuItem(
              icon: Icons.settings_outlined,
              title: 'Settings',
              subtitle: 'Appearance',
              onTap: () => open(AppRoutes.settings)),
        ]),
        ProfileMenuGroup(title: 'Support', children: [
          ProfileMenuItem(
              icon: Icons.help_outline,
              title: 'Help & support',
              onTap: () => open(AppRoutes.help)),
          ProfileMenuItem(
              icon: Icons.info_outline,
              title: 'About RizqMart',
              onTap: () => open(AppRoutes.aboutUs)),
        ]),
      ],
    );
  }
}
