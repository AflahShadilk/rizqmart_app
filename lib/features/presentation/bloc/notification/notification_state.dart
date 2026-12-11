import 'package:equatable/equatable.dart';
import 'package:rizqmart/features/data/model/main/notification_model.dart';

/// Base abstract class representing the various states of notification data.
abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object> get props => [];
}

class NotificationInitialState extends NotificationState {}

class NotificationLoadingState extends NotificationState {}

class NotificationLoadedState extends NotificationState {
  final List<NotificationModel> notifications;
  final int unreadCount;
  final bool isUpdating;
  final String? message;

  const NotificationLoadedState(
      {required this.notifications,
      required this.unreadCount,
      this.isUpdating = false,
      this.message});

  @override
  List<Object> get props =>
      [notifications, unreadCount, isUpdating, message ?? ''];
}

class NotificationErrorState extends NotificationState {
  final String message;

  const NotificationErrorState(this.message);

  @override
  List<Object> get props => [message];
}
