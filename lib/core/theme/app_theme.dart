import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_page_transition.dart';
import 'package:rizqmart/core/theme/app_colors.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary500,
      brightness: brightness,
    ).copyWith(
      primary: dark ? AppColors.primary400 : AppColors.primary500,
      onPrimary: dark ? AppColors.lightText : AppColors.white,
      primaryContainer: dark
          ? AppColors.darkPrimaryContainer
          : AppColors.lightPrimaryContainer,
      onPrimaryContainer: dark ? AppColors.darkText : AppColors.primary600,
      secondary: dark ? AppColors.secondary400 : AppColors.secondary500,
      onSecondary: AppColors.lightText,
      secondaryContainer:
          dark ? AppColors.secondary600 : AppColors.secondary400,
      onSecondaryContainer: dark ? AppColors.darkText : AppColors.lightText,
      surface: dark ? AppColors.darkCard : AppColors.lightCard,
      onSurface: dark ? AppColors.darkText : AppColors.lightText,
      onSurfaceVariant:
          dark ? AppColors.darkSecondaryText : AppColors.lightSecondaryText,
      surfaceContainerLow:
          dark ? AppColors.darkBackground : AppColors.lightBackground,
      surfaceContainer: dark ? AppColors.darkCard : AppColors.lightCard,
      surfaceContainerHigh:
          dark ? AppColors.darkContainer : AppColors.lightContainer,
      surfaceContainerHighest:
          dark ? AppColors.darkContainer : AppColors.lightContainer,
      outline: dark ? AppColors.darkOutline : AppColors.lightOutline,
      outlineVariant:
          dark ? AppColors.darkOutlineVariant : AppColors.lightOutlineVariant,
      error: dark ? AppColors.errorDark : AppColors.error500,
      onError: dark ? AppColors.darkErrorContainer : AppColors.white,
      errorContainer:
          dark ? AppColors.darkErrorContainer : AppColors.lightErrorContainer,
      onErrorContainer: dark ? AppColors.errorDark : AppColors.error500,
      surfaceTint: Colors.transparent,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: SharedAxisPageTransitionsBuilder(),
        TargetPlatform.fuchsia: SharedAxisPageTransitionsBuilder(),
        TargetPlatform.linux: SharedAxisPageTransitionsBuilder(),
        TargetPlatform.windows: SharedAxisPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      }),
      fontFamily: 'Manrope',
      textTheme: Typography.material2021().englishLike.apply(
            fontFamily: 'Manrope',
            fontFamilyFallback: const ['Roboto', 'Arial', 'sans-serif'],
            bodyColor: scheme.onSurface,
            displayColor: scheme.onSurface,
          ),
      fontFamilyFallback: const ['Roboto', 'Arial', 'sans-serif'],
      scaffoldBackgroundColor:
          dark ? AppColors.darkBackground : AppColors.lightBackground,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );
    final text = base.textTheme.copyWith(
      headlineSmall:
          base.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      titleLarge:
          base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium:
          base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.5),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.5),
      labelLarge:
          base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    );
    final buttonStyle = ElevatedButton.styleFrom(
      minimumSize: const Size(AppSpacing.touchTarget, AppSpacing.touchTarget),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl, vertical: AppSpacing.md),
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
      disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
      elevation: 0,
      textStyle: text.labelLarge,
      shape: shape,
    );
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize:
              const Size(AppSpacing.touchTarget, AppSpacing.touchTarget),
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          foregroundColor: scheme.primary,
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize:
              const Size(AppSpacing.touchTarget, AppSpacing.touchTarget),
          foregroundColor: scheme.primary,
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize:
              const Size(AppSpacing.touchTarget, AppSpacing.touchTarget),
          foregroundColor: scheme.onSurfaceVariant,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        errorStyle: text.bodySmall?.copyWith(color: scheme.error),
        errorMaxLines: 3,
        // Filled fields carry a light outline; focus and errors get the
        // strong colours.
        border: border(scheme.outlineVariant),
        enabledBorder: border(scheme.outlineVariant),
        focusedBorder: border(scheme.primary, 2),
        errorBorder: border(scheme.error),
        focusedErrorBorder: border(scheme.error, 2),
        disabledBorder: border(scheme.outlineVariant),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.dialogRadius),
        ),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyLarge,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primaryContainer,
        disabledColor: scheme.surfaceContainerHighest,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle:
            text.labelLarge?.copyWith(color: scheme.onPrimaryContainer),
        checkmarkColor: scheme.onPrimaryContainer,
        side: BorderSide(color: scheme.outline),
        shape: shape,
        padding: const EdgeInsets.all(AppSpacing.sm),
      ),
      dividerTheme:
          DividerThemeData(color: scheme.outlineVariant, thickness: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle:
            text.bodyMedium?.copyWith(color: scheme.onInverseSurface),
        shape: shape,
      ),
    );
  }
}
