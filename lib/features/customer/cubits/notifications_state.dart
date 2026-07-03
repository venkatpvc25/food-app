part of '../screens.dart';

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = ViewStatus.initial,
    this.notifications = const [],
    this.errorMessage,
  });

  final ViewStatus status;
  final List<NotificationModel> notifications;
  final String? errorMessage;

  NotificationsState copyWith({
    ViewStatus? status,
    List<NotificationModel>? notifications,
    String? errorMessage,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, notifications, errorMessage];
}
