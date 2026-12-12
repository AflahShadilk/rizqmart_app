import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizqmart/core/theme/app_colors.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/core/theme/color_getter.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_cubit.dart';
import 'package:rizqmart/features/presentation/widgets/bloc helper/circular_progress.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/elevated_buttons.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/back_button_common.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/reusable_main_button.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'package:rizqmart/features/presentation/widgets/common/auth_text_field.dart';
import 'package:rizqmart/features/presentation/widgets/common/not_found_page.dart';
import 'package:rizqmart/features/presentation/widgets/dialogs/logout_dailog.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/reusable_image_container.dart';
import 'package:rizqmart/features/presentation/widgets/page_reusable_widgets/image_relate/image_place_holder.dart';
import 'package:rizqmart/features/presentation/widgets/search_helper/empty_product_state.dart';
import 'package:shimmer/shimmer.dart';

double contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return ((first > second ? first : second) + 0.05) /
      ((first < second ? first : second) + 0.05);
}

Widget host(ThemeData theme, Widget child, {double scale = 1}) => MaterialApp(
      theme: theme,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: app!,
      ),
      home: Scaffold(body: child),
    );

void main() {
  test('ThemeCubit retains its API and toggles both ways', () async {
    final cubit = ThemeCubit();
    expect(cubit.state.isDarkMode, isFalse);
    expect(ThemeCubit.lightTheme, same(AppTheme.light));
    expect(ThemeCubit.darkTheme, same(AppTheme.dark));
    cubit.toggleTheme();
    expect(cubit.state.isDarkMode, isTrue);
    cubit.toggleTheme();
    expect(cubit.state.isDarkMode, isFalse);
    await cubit.close();
  });

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    final mode = theme.brightness.name;
    testWidgets('$mode back button is labelled and readable', (tester) async {
      await tester.pumpWidget(host(theme, const BackButtonCommon()));
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(tester.widget<Icon>(find.byType(Icon)).color,
          theme.colorScheme.onSurface);
    });
    test('$mode text and semantic colour pairs have readable contrast', () {
      final cs = theme.colorScheme;
      final pairs = [
        (cs.onSurface, cs.surface),
        (cs.onSurfaceVariant, cs.surface),
        (cs.onSurfaceVariant, cs.surfaceContainerHighest),
        (cs.onPrimary, cs.primary),
        (cs.onPrimaryContainer, cs.primaryContainer),
        (cs.onSecondary, cs.secondary),
        (cs.onSecondaryContainer, cs.secondaryContainer),
        (cs.onError, cs.error),
        (cs.onErrorContainer, cs.errorContainer),
        (cs.error, cs.surfaceContainerHighest),
        (cs.success, cs.surface),
        (cs.warning, cs.surface),
        (cs.info, cs.surface),
      ];
      for (final pair in pairs) {
        expect(contrast(pair.$1, pair.$2), greaterThanOrEqualTo(4.5),
            reason: '$mode: ${pair.$1} on ${pair.$2}');
      }
      expect(contrast(cs.outline, cs.surfaceContainerHighest),
          greaterThanOrEqualTo(3));
      expect(theme.textTheme.bodyLarge?.fontFamily, 'Manrope');
      expect(theme.textTheme.bodyLarge?.fontSize, 16);
      expect(theme.textTheme.titleLarge?.fontSize, 22);
      expect(
          theme.scaffoldBackgroundColor,
          mode == 'light'
              ? AppColors.lightBackground
              : AppColors.darkBackground);
    });

    testWidgets('$mode button enabled, disabled and loading states',
        (tester) async {
      var presses = 0;
      await tester.pumpWidget(host(
          theme,
          Column(children: [
            MainButton(label: 'Continue', onPress: () => presses++),
            const MainButton(label: 'Unavailable', onPress: null),
            MainButton(
                label: 'Saving', onPress: () => presses++, isLoading: true),
          ])));
      final buttons = tester
          .widgetList<ElevatedButton>(find.byType(ElevatedButton))
          .toList();
      expect(buttons[0].onPressed, isNotNull);
      expect(buttons[1].onPressed, isNull);
      expect(buttons[2].onPressed, isNull);
      expect(tester.getSize(find.byType(ElevatedButton).first).height,
          greaterThanOrEqualTo(48));
      await tester.tap(find.text('Continue'));
      expect(presses, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final disabledColor = theme.elevatedButtonTheme.style!.foregroundColor!
          .resolve({WidgetState.disabled});
      final label = tester.widget<Text>(find.text('Unavailable'));
      expect(label.style?.color, isNull);
      expect(
        DefaultTextStyle.of(tester.element(find.text('Unavailable')))
            .style
            .color,
        disabledColor,
      );
      expect(disabledColor, isNot(theme.colorScheme.onPrimary));
    });

    testWidgets('$mode input validates, focuses, toggles password and disables',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(host(
          theme,
          Form(
            key: formKey,
            child: const TextFormFLogin(
              hint: 'Password',
              obscureText: true,
              validator: requiredValue,
            ),
          )));
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Enter a value'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'secret');
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText,
          isFalse);
      expect(formKey.currentState!.validate(), isTrue);
      expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .focusNode
              .hasFocus,
          isTrue);
      await tester.pumpWidget(host(
          theme,
          const TextFormFLogin(
            obscureText: true,
            enabled: false,
          )));
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      expect(
          tester.widget<IconButton>(find.byType(IconButton)).onPressed, isNull);
    });

    for (final size in [const Size(320, 640), const Size(800, 600)]) {
      testWidgets('$mode shared components fit $size at 200% text',
          (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(host(
            theme,
            SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MainButton(
                        label: 'Continue with the selected delivery address',
                        icon: Icons.arrow_forward,
                        onPress: () {}),
                    CustomElevatedButton(
                        fontSize: 18,
                        onPress: () {},
                        color: theme.colorScheme.primary,
                        padding: null,
                        content: 'Sign in securely'),
                    const TextFormFLogin(hint: 'Email address'),
                    Card(
                        child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text('A shared card with readable content',
                                style: theme.textTheme.bodyLarge))),
                    Wrap(children: [
                      FilterChip(
                          label: const Text('Fresh groceries'),
                          selected: true,
                          onSelected: (_) {})
                    ]),
                    const ProductImage(
                        imageUrl: ' ', fallbackName: 'Fresh vegetables'),
                  ]),
            ),
            scale: 2));
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('FV'), findsOneWidget);
      });
    }

    testWidgets(
        '$mode empty/error states keep actions reachable on short screens',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 320));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var retried = false;
      await tester.pumpWidget(host(
          theme,
          AppStateView(
            icon: Icons.wifi_off_outlined,
            title: 'Unable to load products',
            message: 'Check your connection and try again.',
            isError: true,
            actionLabel: 'Try again',
            onAction: () => retried = true,
          ),
          scale: 2));
      await tester.ensureVisible(find.text('Try again'));
      await tester.tap(find.text('Try again'));
      expect(retried, isTrue);
      expect(tester.takeException(), isNull);
      var cleared = false;
      await tester.pumpWidget(host(
          theme,
          EmptyProductState(
            isSearching: true,
            searchText: 'Long search',
            onPress: () => cleared = true,
          )));
      await tester.ensureVisible(find.text('Clear Search'));
      await tester.tap(find.text('Clear Search'));
      expect(cleared, isTrue);
    });

    testWidgets('$mode image fallback and reduced motion', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(host(
          theme,
          const Column(children: [
            ProductImage(imageUrl: null, width: 100, fallbackName: '🥕 Fresh'),
            ProductImage(imageUrl: ' ', width: 100),
          ])));
      expect(find.text('🥕F'), findsOneWidget);
      expect(find.bySemanticsLabel('Image unavailable for 🥕 Fresh'),
          findsOneWidget);
      expect(find.bySemanticsLabel('Image unavailable'), findsOneWidget);
      semantics.dispose();
      await tester.pumpWidget(host(
          theme,
          const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: ShimmerPlaceholder(),
          )));
      expect(find.byType(Shimmer), findsNothing);
    });

    testWidgets('$mode signing-out dialog wraps at large text', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(host(
          theme,
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showLoadingDialog(context),
              child: const Text('Open dialog'),
            ),
          ),
          scale: 2));
      await tester.tap(find.text('Open dialog'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Signing out...'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$mode navigation push/pop and loading label', (tester) async {
      await tester.pumpWidget(host(
          theme,
          Builder(
              builder: (context) => MainButton(
                    label: 'Open',
                    onPress: () =>
                        Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => const NotFoundPage(),
                    )),
                  ))));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('404 - Page Not Found!'), findsOneWidget);
      Navigator.of(tester.element(find.byType(NotFoundPage))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Open'), findsOneWidget);
      await tester
          .pumpWidget(host(theme, const CustomCircularProgressIndicator()));
      expect(
          tester
              .widget<CircularProgressIndicator>(
                  find.byType(CircularProgressIndicator))
              .semanticsLabel,
          'Loading');
    });
  }
}

String? requiredValue(String? value) =>
    value == null || value.isEmpty ? 'Enter a value' : null;
