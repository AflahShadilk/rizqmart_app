import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_cubit.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_state.dart';
import 'package:rizqmart/features/presentation/pages/main/profile/help&about&setting/settings_page.dart';
import 'package:rizqmart/features/presentation/routes/rout_generator.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';

void main() {
  testWidgets('settings uses the app theme and supports navigation back',
      (tester) async {
    final cubit = ThemeCubit();
    await tester.pumpWidget(BlocProvider.value(
      value: cubit,
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, state) => MaterialApp(
          theme: ThemeCubit.lightTheme,
          darkTheme: ThemeCubit.darkTheme,
          themeMode: state.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          onGenerateRoute: RouteGenerator.onGenerate,
          home: const SettingsPage(),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(cubit.state.isDarkMode, isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(cubit.state.isDarkMode, isTrue);
    expect(Theme.of(tester.element(find.byType(SettingsPage))).brightness,
        Brightness.dark);
    final context = tester.element(find.byType(SettingsPage));
    Navigator.of(context).pushNamed(AppRoutes.settings);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage, skipOffstage: false), findsNWidgets(2));
    Navigator.of(context).pop();
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(cubit.state.isDarkMode, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await cubit.close();
  });
}
