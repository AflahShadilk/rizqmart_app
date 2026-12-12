import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rizqmart/core/theme/app_spacing.dart';
import 'package:rizqmart/core/theme/context_theme.dart';
import 'package:rizqmart/features/domain/entities/main/message_entity.dart';

/// One chat message with its send time.
class ChatBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMe;

  const ChatBubble({super.key, required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('h:mm a').format(message.timestamp.toLocal());
    final background =
        isMe ? context.cs.primary : context.cs.surfaceContainerHighest;
    final foreground = isMe ? context.cs.onPrimary : context.cs.onSurface;
    const radius = Radius.circular(18);
    const tail = Radius.circular(6);
    return Semantics(
      label: '${isMe ? 'You' : 'Support'}, $time: ${message.text}',
      excludeSemantics: true,
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: 0.8,
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: Align(
            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg, vertical: AppSpacing.md - 2),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.only(
                  topLeft: radius,
                  topRight: radius,
                  bottomLeft: isMe ? radius : tail,
                  bottomRight: isMe ? tail : radius,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message.text,
                      style:
                          context.ts.bodyMedium?.copyWith(color: foreground)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(time,
                      style: context.ts.labelSmall?.copyWith(
                          color: foreground.withValues(alpha: 0.75))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
