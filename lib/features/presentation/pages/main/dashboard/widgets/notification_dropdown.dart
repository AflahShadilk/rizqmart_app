import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_event.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_state.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';
import 'notification_dropdown_header.dart';
import 'notification_dropdown_footer.dart';
import 'notification_empty_state.dart';
import 'dropdown_notification_item.dart';
import 'notification_status_message.dart';

class NotificationDropdown extends StatelessWidget {
  final VoidCallback? onClose;
  const NotificationDropdown({super.key, this.onClose});
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        NotificationDropdownHeader(onClose: onClose),
        const Divider(height: 1),
        Expanded(child: BlocBuilder<NotificationBloc, NotificationState>(
            builder: (context, state) {
          if (state is NotificationLoadingState) {
            return const Center(
                child: CircularProgressIndicator(
                    semanticsLabel: 'Loading notifications'));
          }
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
                      : ListView.separated(
                          itemCount: state.notifications.take(5).length,
                          separatorBuilder: (_, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) =>
                              DropdownNotificationItem(
                                  notification: state.notifications[index],
                                  onClose: onClose))),
            ]);
          }
          if (state is NotificationErrorState) {
            return AppStateView(
                icon: Icons.cloud_off_outlined,
                title: 'Notifications unavailable',
                message: 'Please try loading your updates again.',
                actionLabel: 'Retry notifications',
                onAction: () {
                  final bloc = context.read<NotificationBloc>();
                  if (bloc.userId != null) {
                    bloc.add(LoadNotificationsEvent(bloc.userId!));
                  }
                });
          }
          return const NotificationEmptyState();
        })),
        const Divider(height: 1),
        NotificationDropdownFooter(onClose: onClose),
      ]);
}
