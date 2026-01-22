import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repositories/notification_repository.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository _notificationRepository;

  NotificationBloc({required NotificationRepository notificationRepository})
      : _notificationRepository = notificationRepository,
        super(NotificationInitial()) {
    on<LoadNotifications>(_onLoadNotifications);
    on<MarkNotificationAsRead>(_onMarkNotificationAsRead);
  }

  Future<void> _onLoadNotifications(
    LoadNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());
    try {
      final response = await _notificationRepository.getNotifications();
      if (response.success && response.data != null) {
        emit(NotificationsLoaded(response.data!));
      } else {
        emit(NotificationError(response.message));
      }
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onMarkNotificationAsRead(
    MarkNotificationAsRead event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _notificationRepository.markAsRead(event.notificationId);
      // Refresh current list after marking as read
      final currentState = state;
      if (currentState is NotificationsLoaded) {
        final response = await _notificationRepository.getNotifications();
        if (response.success && response.data != null) {
          emit(NotificationsLoaded(response.data!));
        }
      }
    } catch (e) {
      // Silently handle errors for background updates
    }
  }
}
