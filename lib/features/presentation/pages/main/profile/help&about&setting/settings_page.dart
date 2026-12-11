import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_state.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/widgets/info_card.dart';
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
                  title: const Text('Dark theme'),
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
              ListTile(
                leading: const Icon(Icons.help_outline),
                title: const Text('Help & support'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, AppRoutes.help),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About RizqMart'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, AppRoutes.aboutUs),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
