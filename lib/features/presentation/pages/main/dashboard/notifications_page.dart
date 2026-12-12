import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/data/model/main/notification_model.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_event.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_state.dart';
import 'package:rizqmart/features/presentation/routes/app_navigation.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'widgets/notification_actions.dart';
import 'widgets/notification_empty_state.dart';
import 'widgets/notification_item.dart';
import 'widgets/notification_status_message.dart';

class NotificationsPage extends StatefulWidget {
  final FirebaseAuth? auth;
  const NotificationsPage({super.key, this.auth});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final String? _userId;
  @override
  void initState() {
    super.initState();
    final bloc = context.read<NotificationBloc>();
    _userId = (widget.auth ?? FirebaseAuth.instance).currentUser?.uid;
    if (_userId != null && bloc.userId != _userId) {
      bloc.add(LoadNotificationsEvent(_userId));
    }
    if (_userId == null) bloc.add(const ResetNotificationsEvent());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Notifications'),
            toolbarHeight:
                MediaQuery.textScalerOf(context).scale(48).clamp(56, 112),
            actions: const [NotificationActions()]),
        body: _userId == null
            ? AppStateView(
                icon: Icons.person_outline,
                title: 'Sign in to see your updates',
                message: 'Your notifications are linked to your account.',
                actionLabel: 'Sign in',
                onAction: () => AppNavigation.showSignIn(context))
            : BlocBuilder<NotificationBloc, NotificationState>(
                builder: (context, state) {
                if (state is NotificationLoadedState) {
                  return Column(children: [
                    if (state.message != null)
                      NotificationStatusMessage(message: state.message!),
                    if (state.isUpdating)
                      const LinearProgressIndicator(
                          semanticsLabel: 'Updating notifications'),
                    Expanded(
                        child: state.notifications.isEmpty
                            ? const NotificationEmptyState()
                            : _NotificationList(
                                notifications: state.notifications,
                                userId: _userId)),
                  ]);
                }
                if (state is NotificationErrorState) {
                  return AppStateView(
                      icon: Icons.cloud_off_outlined,
                      title: 'Notifications unavailable',
                      message: 'Please try loading your updates again.',
                      actionLabel: 'Retry notifications',
                      onAction: () => context
                          .read<NotificationBloc>()
                          .add(LoadNotificationsEvent(_userId)));
                }
                return const Center(
                    child: CircularProgressIndicator(
                        semanticsLabel: 'Loading notifications'));
              }),
      );
}

/// Notifications under "Today" and "Earlier" headers. Swiping an unread
/// row right marks it read without opening it.
class _NotificationList extends StatelessWidget {
  final List<NotificationModel> notifications;
  final String userId;
  const _NotificationList({required this.notifications, required this.userId});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    bool today(NotificationModel n) {
      final t = n.timestamp.toLocal();
      return t.year == now.year && t.month == now.month && t.day == now.day;
    }

    final groups = [
      ('Today', notifications.where(today).toList()),
      ('Earlier', notifications.where((n) => !today(n)).toList()),
    ];
    final theme = Theme.of(context);
    return ListView(children: [
      for (final (label, items) in groups)
        if (items.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Semantics(
              header: true,
              child: Text(label,
                  style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700)),
            ),
          ),
          for (final notification in items) ...[
            notification.isRead
                ? NotificationItem(notification: notification)
                : Dismissible(
                    key: ValueKey('read-${notification.id}'),
                    direction: DismissDirection.startToEnd,
                    background: ColoredBox(
                      color: theme.colorScheme.primaryContainer,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 24),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.done_all_rounded,
                                color: theme.colorScheme.onPrimaryContainer),
                            const SizedBox(width: 8),
                            Text('Mark as read',
                                style: theme.textTheme.labelLarge?.copyWith(
                                    color:
                                        theme.colorScheme.onPrimaryContainer)),
                          ]),
                        ),
                      ),
                    ),
                    confirmDismiss: (_) async {
                      context.read<NotificationBloc>().add(MarkAsReadEvent(
                          userId: userId, notificationId: notification.id));
                      return false;
                    },
                    child: NotificationItem(notification: notification),
                  ),
            const Divider(height: 1),
          ],
        ],
    ]);
  }
}
