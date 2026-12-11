import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';

/// Day label shown above the first message of each day.
class ChatDateDivider extends StatelessWidget {
  final DateTime timestamp;
  final DateTime? now;

  const ChatDateDivider({super.key, required this.timestamp, this.now});

  static String label(DateTime day, DateTime now) {
    final date = DateTime(day.year, day.month, day.day);
    final today = DateTime(now.year, now.month, now.day);
    final difference = today.difference(date).inDays;
    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    return DateFormat(day.year == now.year ? 'd MMMM' : 'd MMMM yyyy')
        .format(day);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: context.cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          ),
          child: Text(label(timestamp, now ?? DateTime.now()),
              style: context.ts.labelMedium
                  ?.copyWith(color: context.cs.onSurfaceVariant)),
        ),
      ),
    );
  }
}
