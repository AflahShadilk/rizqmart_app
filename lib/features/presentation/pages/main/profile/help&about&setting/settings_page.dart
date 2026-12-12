import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_state.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/widgets/info_card.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/widget/profile_menu_item.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';

/// App preferences. The theme choice is saved on this device.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: InfoPageBody(
        children: [
          InfoCard(
            title: 'Appearance',
            children: [
              BlocBuilder<ThemeCubit, ThemeState>(
                builder: (context, state) => SwitchListTile(
                  secondary: const TonalIcon(Icons.dark_mode_outlined),
                  title: Text('Dark theme',
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Saved on this device'),
                  value: state.isDarkMode,
                  onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
                ),
              ),
            ],
          ),
          InfoCard(
            title: 'More',
            children: [
              ProfileMenuItem(
                icon: Icons.help_outline,
                title: 'Help & support',
                onTap: () => Navigator.pushNamed(context, AppRoutes.help),
              ),
              const Divider(height: 1, indent: 72),
              ProfileMenuItem(
                icon: Icons.info_outline,
                title: 'About RizqMart',
                onTap: () => Navigator.pushNamed(context, AppRoutes.aboutUs),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
