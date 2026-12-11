import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/theme/app_colors.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit() : super(const ThemeState(isDarkMode: false));

  // Retain these names for existing callers while pages migrate to ColorScheme.
  static const Color brandPrimary = AppColors.primary500;
  static const Color brandPrimarySoft = AppColors.primary400;
  static const Color brandSecondary = AppColors.secondary500;
  static const Color brandSecondarySoft = AppColors.secondary400;
  static const Color bgLight = AppColors.lightBackground;
  static const Color bgDark = AppColors.darkBackground;
  static const Color surfaceLight = AppColors.lightCard;
  static const Color surfaceDark = AppColors.darkCard;
  static const Color textPrimaryLight = AppColors.lightText;
  static const Color textPrimaryDark = AppColors.darkText;
  static const Color textSecondaryLight = AppColors.lightSecondaryText;
  static const Color textSecondaryDark = AppColors.darkSecondaryText;
  static const Color success = AppColors.success500;
  static const Color error = AppColors.error500;
  static const Color warning = AppColors.warning500;
  static const Color info = AppColors.info500;

  static final ThemeData lightTheme = AppTheme.light;
  static final ThemeData darkTheme = AppTheme.dark;

  void toggleTheme() => emit(ThemeState(isDarkMode: !state.isDarkMode));
}
