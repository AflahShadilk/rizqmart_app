import 'package:flutter/material.dart';
import 'notification_actions.dart';

class NotificationDropdownHeader extends StatelessWidget {
  final VoidCallback? onClose;
  const NotificationDropdownHeader({super.key, this.onClose});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
      child: Row(children: [
        Expanded(
            child: Text('Notifications',
                style: Theme.of(context).textTheme.titleLarge)),
        const NotificationActions(),
        if (onClose != null)
          IconButton(
              tooltip: 'Close notifications',
              onPressed: onClose,
              icon: const Icon(Icons.close)),
      ]));
}
