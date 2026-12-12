import 'package:flutter/material.dart';
import 'package:rizqmart/features/data/model/main/notification_model.dart';
import 'notification_item.dart';

class DropdownNotificationItem extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback? onClose;
  const DropdownNotificationItem(
      {super.key, required this.notification, this.onClose});
  @override
  Widget build(BuildContext context) => NotificationItem(
      notification: notification, compact: true, onClose: onClose);
}
