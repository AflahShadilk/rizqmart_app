import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rizqmart/core/theme/app_colors.dart';
import 'package:rizqmart/core/theme/app_theme.dart';
import 'package:rizqmart/features/presentation/cubits/theme/theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  static const prefsKey = 'theme_dark_mode';

  final Future<SharedPreferences> Function() _prefs;
  bool _changedByUser = false;

  ThemeCubit({Future<SharedPreferences> Function()? prefs})
      : _prefs = prefs ?? SharedPreferences.getInstance,
        super(const ThemeState(isDarkMode: false));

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

  /// Applies the saved choice unless the user already changed it this run.
  Future<void> restore() async {
    try {
      final saved = (await _prefs()).getBool(prefsKey);
      if (saved != null && !_changedByUser && !isClosed) {
        emit(ThemeState(isDarkMode: saved));
      }
    } catch (_) {
      // Preferences unavailable: keep the default theme.
    }
  }

  void toggleTheme() {
    _changedByUser = true;
    final isDarkMode = !state.isDarkMode;
    emit(ThemeState(isDarkMode: isDarkMode));
    _save(isDarkMode);
  }

  Future<void> _save(bool isDarkMode) async {
    try {
      await (await _prefs()).setBool(prefsKey, isDarkMode);
    } catch (_) {
      // Not persisted; the choice still applies for this session.
    }
  }
}
