import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'helpers/auth_test_app.dart';

Widget _pushApp({required bool reduceMotion}) => MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery(
          data:
              MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
          child: child!),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const Scaffold(body: Text('Second page')))),
            child: const Text('Open'),
          ),
        ),
      ),
    );

double _lowestOpacity(WidgetTester tester) => tester
    .widgetList<FadeTransition>(find.ancestor(
        of: find.text('Second page'), matching: find.byType(FadeTransition)))
    .fold(1.0,
        (low, fade) => fade.opacity.value < low ? fade.opacity.value : low);

void main() {
  group('page transitions', () {
    testWidgets('new page fades in (Android is the test default)',
        (tester) async {
      await tester.pumpWidget(_pushApp(reduceMotion: false));
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(_lowestOpacity(tester), lessThan(1));
      await tester.pumpAndSettle();
      expect(_lowestOpacity(tester), 1);
    });

    testWidgets('reduce motion shows the new page at once', (tester) async {
      await tester.pumpWidget(_pushApp(reduceMotion: true));
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(_lowestOpacity(tester), 1);
      await tester.pumpAndSettle();
    });
  });

  testWidgets('splash shows a spinner only when start-up is slow',
      (tester) async {
    SharedPreferences.setMockInitialValues({'welcome': true});
    final fixtures = AuthFixtures();
    addTearDown(fixtures.close);
    final pending = Completer<bool>();
    await tester.pumpWidget(AuthTestApp(
        fixtures: fixtures,
        initialRoute: AppRoutes.splash,
        restoreSession: () => pending.future));
    await tester.pump();
    expect(find.text('Rizq Mart'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.bySemanticsLabel('Restoring your session'), findsOneWidget);
    pending.complete(false);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
