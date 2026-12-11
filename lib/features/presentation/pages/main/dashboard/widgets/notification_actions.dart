import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_event.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_state.dart';

class NotificationActions extends StatelessWidget {
  const NotificationActions({super.key});
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
        final bloc = context.read<NotificationBloc>();
        final canUpdate = state is NotificationLoadedState &&
            state.notifications.isNotEmpty &&
            !state.isUpdating &&
            bloc.userId != null;
        return PopupMenuButton<String>(
            tooltip: 'Notification actions',
            enabled: canUpdate,
            onSelected: (action) async {
              final userId = bloc.userId;
              if (userId == null) return;
              if (action == 'read') {
                bloc.add(MarkAllAsReadEvent(userId));
                return;
              }
              final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                          title: const Text('Clear all notifications?'),
                          content: const Text(
                              'This removes all notifications from your list.'),
                          actions: [
                            TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Cancel')),
                            TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: const Text('Clear all')),
                          ]));
              if (confirmed == true &&
                  !bloc.isClosed &&
                  bloc.userId == userId) {
                bloc.add(ClearAllNotificationsEvent(userId));
              }
            },
            itemBuilder: (_) => [
                  PopupMenuItem(
                      value: 'read',
                      enabled: canUpdate && state.unreadCount > 0,
                      child: const Text('Mark all as read')),
                  const PopupMenuItem(value: 'clear', child: Text('Clear all')),
                ]);
      });
}
