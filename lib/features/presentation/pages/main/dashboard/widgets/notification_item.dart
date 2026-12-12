import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/data/model/main/notification_model.dart';
import 'package:rizqmart/features/data/data_source/services/notification_service.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_event.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';
import 'notification_icon.dart';

class NotificationItem extends StatelessWidget {
  final NotificationModel notification;
  final bool compact;
  final VoidCallback? onClose;
  const NotificationItem(
      {super.key,
      required this.notification,
      this.compact = false,
      this.onClose});

  void _open(BuildContext context) {
    final bloc = context.read<NotificationBloc>();
    final navigator = Navigator.of(context, rootNavigator: true);
    if (!notification.isRead && bloc.userId != null) {
      bloc.add(MarkAsReadEvent(
          userId: bloc.userId!, notificationId: notification.id));
    }
    onClose?.call();
    if (notification.type == 'order') {
      navigator.pushNamed(AppRoutes.orders);
    } else if (notification.type == 'chat') {
      final data = Map<String, dynamic>.of(notification.data ?? {});
      final id = data['orderId'];
      if (id is! String || id.trim().isEmpty) {
        data['orderId'] = notification.referenceId;
      }
      data['sellerName'] = data['deliveryPartnerName'] ?? data['sellerName'];
      final args = chatArgumentsFromNotification(data);
      navigator.pushNamed(args == null ? AppRoutes.orders : AppRoutes.chat,
          arguments: args);
    } else if (compact) {
      navigator.pushNamed(AppRoutes.notifications);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final timestamp = notification.timestamp.toLocal();
    final time =
        '${localizations.formatShortDate(timestamp)} · ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(timestamp))}';
    return Material(
        color: notification.isRead
            ? theme.colorScheme.surface
            : theme.colorScheme.primaryContainer.withValues(alpha: 0.25),
        child: InkWell(
          onTap: () => _open(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ExcludeSemantics(
                  child: NotificationIcon(
                      type: notification.type, isRead: notification.isRead)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(notification.title,
                        semanticsLabel: notification.isRead
                            ? null
                            : 'Unread, ${notification.title}',
                        maxLines: compact ? 2 : null,
                        overflow: compact ? TextOverflow.ellipsis : null,
                        style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: notification.isRead
                                ? FontWeight.w500
                                : FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(notification.body,
                        maxLines: compact ? 2 : null,
                        overflow: compact ? TextOverflow.ellipsis : null,
                        style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    Text(time,
                        style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ])),
              if (!notification.isRead)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 6),
                  child: ExcludeSemantics(
                    child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle)),
                  ),
                ),
            ]),
          ),
        ));
  }
}
