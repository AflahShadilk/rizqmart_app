import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';

class MainButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPress;
  final Color? color;
  final Color? textColor;
  final bool isLoading;

  const MainButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPress,
    this.color,
    this.textColor,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = textColor ?? scheme.onPrimary;
    final enabled = onPress != null && !isLoading;
    return Semantics(
      liveRegion: isLoading,
      child: ElevatedButton(
        onPressed: enabled ? onPress : null,
        style: ElevatedButton.styleFrom(
          // Primary actions are 52 high (section 2A.1).
          minimumSize: const Size(AppSpacing.touchTarget, 52),
          backgroundColor: color,
          foregroundColor: foreground,
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading) ...[
              SizedBox(
                width: AppSpacing.xl,
                height: AppSpacing.xl,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: scheme.onSurface.withValues(alpha: 0.38),
                  semanticsLabel: 'Loading',
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ] else if (icon != null) ...[
              Icon(
                icon,
                color: enabled
                    ? foreground
                    : scheme.onSurface.withValues(alpha: 0.38),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
