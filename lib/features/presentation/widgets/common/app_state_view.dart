import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/presentation/widgets/buttons/reusable_main_button.dart';

class AppStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isError;

  const AppStateView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.isError = false,
  }) : assert((actionLabel == null) == (onAction == null));

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: context.pagePadding,
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppSpacing.contentMaxWidth),
          child: Semantics(
            liveRegion: isError,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon,
                    size: AppSpacing.touchTarget,
                    color: isError ? context.cs.error : context.cs.primary),
                const SizedBox(height: AppSpacing.lg),
                Text(title,
                    style: context.ts.titleLarge, textAlign: TextAlign.center),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    message!,
                    style: context.ts.bodyLarge
                        ?.copyWith(color: context.cs.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ],
                if (onAction != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  MainButton(label: actionLabel!, onPress: onAction),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
