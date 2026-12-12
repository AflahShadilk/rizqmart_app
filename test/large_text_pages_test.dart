import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_cubit.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/about_us_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/help_page.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/settings_page.dart';
import 'package:rizqmart/features/presentation/pages/onboarding/welcome1.dart';

/// Pages restyled in M18 must fit a 320 px phone at 200% text in both
/// themes.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final pages = <String, Widget Function()>{
    'onboarding': () => WelcomeFlow(saveCompletion: () async => true),
    'settings': () => const SettingsPage(),
    'help': () => const HelpPage(),
    'about': () => const AboutUsPage(),
  };

  for (final dark in [false, true]) {
    for (final entry in pages.entries) {
      testWidgets(
          '${entry.key} fits 320 px at 200% text (${dark ? 'dark' : 'light'})',
          (tester) async {
        tester.view
          ..physicalSize = const Size(320, 640)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final theme = ThemeCubit();
        addTearDown(theme.close);
        await tester.pumpWidget(BlocProvider.value(
          value: theme,
          child: MaterialApp(
            theme: dark ? AppTheme.dark : AppTheme.light,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: child!),
            home: entry.value(),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
