import '../../core/models/app_models.dart';
import '../../core/network/api_client.dart';
import 'models/delivery_completion_otp_response.dart';

class DeliveryRepository {
  DeliveryRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<OrderModel>> availableOrders() async {
    final data = await _apiClient.get('/orders/delivery/available');
    return _mapList(data);
  }

  Future<DeliveryDashboardModel> dashboard() async {
    final data = await _apiClient.get('/orders/delivery/dashboard');
    return DeliveryDashboardModel.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  Future<List<OrderModel>> myOrders() async {
    final data = await _apiClient.get('/orders/delivery/my');
    return _mapList(data);
  }

  Future<void> claimOrder(String orderId) async {
    await _apiClient.post('/orders/delivery/$orderId/claim');
  }

  Future<void> pickupOrder(String orderId) async {
    await _apiClient.post('/orders/delivery/$orderId/pickup');
  }

  Future<DeliveryCompletionOtpResponse> requestDeliveryOtp(
    String orderId,
  ) async {
    final data = await _apiClient.post(
      '/orders/delivery/$orderId/delivered/otp',
    );
    return DeliveryCompletionOtpResponse.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  Future<void> deliverOrder({
    required String orderId,
    required String verificationCode,
  }) async {
    await _apiClient.post(
      '/orders/delivery/$orderId/delivered',
      data: {'verificationCode': verificationCode},
    );
  }

  List<OrderModel> _mapList(dynamic data) {
    final list = data as List<dynamic>? ?? <dynamic>[];
    return list
        .map(
          (item) => OrderModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }
}
