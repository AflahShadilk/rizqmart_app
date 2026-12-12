import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rizqmart/core/error/failures.dart';
import 'package:rizqmart/features/data/model/main/notification_model.dart';
import 'package:rizqmart/features/data/repository/main/notification_repository.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository repository;
  StreamSubscription<Either<Failure, List<NotificationModel>>>? _subscription;
  int _generation = 0;
  String? _userId;
  List<NotificationModel>? _items;
  bool _updating = false;
  String? get userId => _userId;

  NotificationBloc(this.repository) : super(NotificationInitialState()) {
    on<LoadNotificationsEvent>(_load);
    on<ResetNotificationsEvent>((event, emit) async {
      _generation++;
      _userId = null;
      _items = null;
      _updating = false;
      final subscription = _subscription;
      _subscription = null;
      emit(NotificationInitialState());
      await subscription?.cancel();
    });
    on<NotificationsUpdatedEvent>((event, emit) {
      if (event.generation != null && event.generation != _generation) return;
      _items = List.unmodifiable([...event.notifications]
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp)));
      emit(_loaded());
    });
    on<NotificationErrorEvent>((event, emit) {
      if (event.generation != null && event.generation != _generation) return;
      emit(_items == null
          ? NotificationErrorState(event.message)
          : _loaded(message: event.message));
    });
    on<MarkAsReadEvent>((event, emit) => _change(event.userId,
        () => repository.markAsRead(event.userId, event.notificationId), emit));
    on<MarkAllAsReadEvent>((event, emit) => _change(
        event.userId, () => repository.markAllAsRead(event.userId), emit));
    on<ClearAllNotificationsEvent>((event, emit) => _change(event.userId,
        () => repository.clearAllNotifications(event.userId), emit));
  }

  NotificationLoadedState _loaded({String? message}) => NotificationLoadedState(
      notifications: _items ?? const [],
      unreadCount: _items?.where((item) => !item.isRead).length ?? 0,
      isUpdating: _updating,
      message: message);

  Future<void> _load(
      LoadNotificationsEvent event, Emitter<NotificationState> emit) async {
    if (_updating && _userId == event.userId) return;
    final generation = ++_generation;
    final subscription = _subscription;
    _subscription = null;
    if (_userId != event.userId) _items = null;
    _userId = event.userId.trim().isEmpty ? null : event.userId;
    _updating = false;
    emit(_items == null ? NotificationLoadingState() : _loaded());
    await subscription?.cancel();
    if (generation != _generation || isClosed) return;
    if (_userId == null) {
      emit(NotificationInitialState());
      return;
    }
    try {
      _subscription = repository.getNotifications(_userId!).listen((result) {
        if (isClosed) return;
        result.fold(
            (failure) => add(NotificationErrorEvent(failure.message,
                generation: generation)),
            (items) =>
                add(NotificationsUpdatedEvent(items, generation: generation)));
      }, onError: (Object error, StackTrace stack) {
        if (!isClosed) {
          add(NotificationErrorEvent(
              'Unable to load notifications. Please try again.',
              generation: generation));
        }
      });
    } catch (_) {
      if (!emit.isDone) {
        const message = 'Unable to load notifications. Please try again.';
        emit(_items == null
            ? NotificationErrorState(message)
            : _loaded(message: message));
      }
    }
  }

  Future<void> _change(
      String userId,
      Future<Either<Failure, void>> Function() operation,
      Emitter<NotificationState> emit) async {
    if (_updating || userId != _userId || userId.isEmpty) return;
    final generation = _generation;
    _updating = true;
    emit(_loaded());
    String? error;
    try {
      final result = await operation();
      result.fold((failure) => error = failure.message, (_) {});
    } catch (_) {
      error = 'Unable to update notifications. Please try again.';
    }
    if (generation != _generation || emit.isDone) return;
    _updating = false;
    emit(_loaded(message: error));
  }

  @override
  Future<void> close() async {
    _generation++;
    await _subscription?.cancel();
    return super.close();
  }
}
