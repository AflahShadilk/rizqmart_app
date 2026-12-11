import 'package:flutter/material.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';

/// Replaces the message box when the order's chat is closed.
class ChatCancelledBanner extends StatelessWidget {
  const ChatCancelledBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        color: context.cs.errorContainer,
        child: Row(
          children: [
            Icon(Icons.lock_outline, color: context.cs.onErrorContainer),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'This chat is closed because the order was cancelled. '
                'Use Email support for further help.',
                style: context.ts.bodyMedium
                    ?.copyWith(color: context.cs.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
