import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_bloc.dart';
import 'package:rizqmart/features/presentation/bloc/notification/notification_event.dart';

class NotificationStatusMessage extends StatelessWidget {
  final String message;
  const NotificationStatusMessage({super.key, required this.message});

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.all(12),
      child: Column(children: [
        Semantics(
            liveRegion: true,
            child: Text(message,
                style: TextStyle(color: Theme.of(context).colorScheme.error))),
        TextButton(
            onPressed: () {
              final bloc = context.read<NotificationBloc>();
              if (bloc.userId != null) {
                bloc.add(LoadNotificationsEvent(bloc.userId!));
              }
            },
            child: const Text('Retry notifications')),
      ]));
}
