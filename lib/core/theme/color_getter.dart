import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_colors.dart';

/// Extension on ColorScheme.
extension ColorSchemeExt on ColorScheme {
  Color get success => brightness == Brightness.dark
      ? AppColors.successDark
      : AppColors.success500;
  Color get warning => brightness == Brightness.dark
      ? AppColors.warningDark
      : AppColors.warning500;
  Color get info =>
      brightness == Brightness.dark ? AppColors.infoDark : AppColors.info500;
}
