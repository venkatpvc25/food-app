part of '../screens.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({
    required CustomerRepository repository,
    required NotificationRefreshBus refreshBus,
  }) : _repository = repository,
       _refreshBus = refreshBus,
       super(const NotificationsState()) {
    _refreshSubscription = _refreshBus.stream.listen((_) => load());
  }

  final CustomerRepository _repository;
  final NotificationRefreshBus _refreshBus;
  late final StreamSubscription<void> _refreshSubscription;

  @override
  Future<void> close() async {
    await _refreshSubscription.cancel();
    return super.close();
  }

  Future<void> load() async {
    emit(state.copyWith(status: ViewStatus.loading, errorMessage: null));
    try {
      final notifications = await _repository.listNotifications();
      emit(
        state.copyWith(
          status: ViewStatus.success,
          notifications: notifications,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> markRead(String notificationId) async {
    await _repository.markNotificationRead(notificationId);
    _refreshBus.refresh();
  }
}
