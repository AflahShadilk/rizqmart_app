import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/routes/app_routes.dart';

class NotificationDropdownFooter extends StatelessWidget {
  final VoidCallback? onClose;
  const NotificationDropdownFooter({super.key, this.onClose});
  @override
  Widget build(BuildContext context) => TextButton(
      onPressed: () {
        final navigator = Navigator.of(context, rootNavigator: true);
        onClose?.call();
        navigator.pushNamed(AppRoutes.notifications);
      },
      child: const Text('View all notifications'));
}
