import 'package:flutter/material.dart';
import 'package:rizqmart/features/presentation/widgets/common/app_state_view.dart';

class NotificationEmptyState extends StatelessWidget {
  const NotificationEmptyState({super.key});
  @override
  Widget build(BuildContext context) => const AppStateView(
      icon: Icons.notifications_none_outlined,
      title: 'No notifications',
      message: 'Your updates will appear here.');
}
