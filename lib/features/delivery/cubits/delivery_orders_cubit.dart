part of '../screens.dart';

class DeliveryOrdersCubit extends Cubit<DeliveryOrdersState> {
  DeliveryOrdersCubit({required DeliveryRepository repository})
    : _repository = repository,
      super(const DeliveryOrdersState());

  final DeliveryRepository _repository;

  Future<void> load() async {
    AppLogger.info('Loading delivery orders', name: 'delivery.orders');
    emit(
      state.copyWith(status: DeliveryViewStatus.loading, errorMessage: null),
    );
    try {
      final dashboard = await _repository.dashboard();
      final availableOrders = await _repository.availableOrders();
      final myOrders = await _repository.myOrders();
      final dashboardOrders = [
        ...dashboard.activeOrders,
        ...dashboard.deliveredOrders,
      ];
      emit(
        state.copyWith(
          status: DeliveryViewStatus.success,
          dashboard: dashboard,
          availableOrders: availableOrders,
          myOrders: dashboardOrders.isEmpty ? myOrders : dashboardOrders,
        ),
      );
      AppLogger.info(
        'Delivery orders loaded: ${availableOrders.length} available, ${dashboard.activeOrderCount} active, ${dashboard.deliveredOrderCount} delivered',
        name: 'delivery.orders',
      );
    } catch (error) {
      AppLogger.error(
        'Delivery orders load failed',
        name: 'delivery.orders',
        error: error,
      );
      emit(
        state.copyWith(
          status: DeliveryViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> claim(String orderId) async {
    AppLogger.info('Claiming delivery order $orderId', name: 'delivery.orders');
    await _repository.claimOrder(orderId);
    await load();
  }

  Future<void> pickup(String orderId) async {
    AppLogger.info(
      'Picking up delivery order $orderId',
      name: 'delivery.orders',
    );
    await _repository.pickupOrder(orderId);
    await load();
  }

  Future<DeliveryCompletionOtpResponse> requestDeliveryOtp(String orderId) {
    AppLogger.info(
      'Requesting delivery OTP for order $orderId',
      name: 'delivery.orders',
    );
    return _repository.requestDeliveryOtp(orderId);
  }

  Future<void> delivered({
    required String orderId,
    required String verificationCode,
  }) async {
    AppLogger.info('Delivering order $orderId', name: 'delivery.orders');
    await _repository.deliverOrder(
      orderId: orderId,
      verificationCode: verificationCode,
    );
    await load();
  }
}
