import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_colors.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/features/presentation/bloc/main/dashboard/dash_state.dart';

class ErrorMessageSnackBar {
  static SnackBar build(FailureLoadingProductState state,
      {BuildContext? context}) {
    final scheme = context == null ? null : Theme.of(context).colorScheme;
    final foreground = scheme?.onErrorContainer ?? AppColors.error500;
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: scheme?.errorContainer ?? AppColors.lightErrorContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      content: Row(
        children: [
          Icon(Icons.error_outline, color: foreground),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(state.error, style: TextStyle(color: foreground)),
          ),
        ],
      ),
      duration: const Duration(seconds: 3),
    );
  }
}
