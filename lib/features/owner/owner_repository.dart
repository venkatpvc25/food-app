import '../../core/models/app_models.dart';
import '../../core/network/api_client.dart';

class OwnerRepository {
  OwnerRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  Future<List<RestaurantModel>> myRestaurants() async {
    final data = await _apiClient.get('/restaurants/my');
    return _mapList(data, RestaurantModel.fromJson);
  }

  Future<void> createRestaurant(RestaurantModel restaurant) async {
    await _apiClient.post('/restaurants', data: restaurant.toJson());
  }

  Future<void> updateRestaurant(RestaurantModel restaurant) async {
    await _apiClient.put(
      '/restaurants/${restaurant.id}',
      data: restaurant.toJson(),
    );
  }

  Future<void> deleteRestaurant(String restaurantId) async {
    await _apiClient.delete('/restaurants/$restaurantId');
  }

  Future<List<CategoryModel>> categories(String restaurantId) async {
    final data = await _apiClient.get('/restaurants/$restaurantId/categories');
    return _mapList(data, CategoryModel.fromJson);
  }

  Future<void> createCategory(
    String restaurantId,
    CategoryModel category,
  ) async {
    await _apiClient.post(
      '/restaurants/$restaurantId/categories',
      data: category.toJson(),
    );
  }

  Future<void> updateCategory(
    String restaurantId,
    CategoryModel category,
  ) async {
    await _apiClient.put(
      '/restaurants/$restaurantId/categories/${category.id}',
      data: category.toJson(),
    );
  }

  Future<void> deleteCategory(String restaurantId, String categoryId) async {
    await _apiClient.delete(
      '/restaurants/$restaurantId/categories/$categoryId',
    );
  }

  Future<List<MenuItemModel>> menuItems(String restaurantId) async {
    final data = await _apiClient.get('/restaurants/$restaurantId/menu');
    return _mapList(data, MenuItemModel.fromJson);
  }

  Future<void> createMenuItem(String restaurantId, MenuItemModel item) async {
    await _apiClient.post(
      '/restaurants/$restaurantId/menu',
      data: item.toJson(),
    );
  }

  Future<void> updateMenuItem(String restaurantId, MenuItemModel item) async {
    await _apiClient.put(
      '/restaurants/$restaurantId/menu/${item.id}',
      data: item.toJson(),
    );
  }

  Future<void> deleteMenuItem(String restaurantId, String menuItemId) async {
    await _apiClient.delete('/restaurants/$restaurantId/menu/$menuItemId');
  }

  Future<List<OrderModel>> restaurantOrders() async {
    final data = await _apiClient.get('/orders/restaurant');
    return _mapList(data, OrderModel.fromJson);
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _apiClient.post(
      '/orders/restaurant/$orderId/status',
      data: {'status': status},
    );
  }

  Future<List<CouponModel>> coupons({String? restaurantId}) async {
    final data = await _apiClient.get(
      '/coupons',
      queryParameters: {
        if (restaurantId != null && restaurantId.isNotEmpty)
          'restaurantId': restaurantId,
      },
    );
    return _mapList(data, CouponModel.fromJson);
  }

  Future<void> createCoupon(CouponModel coupon) async {
    await _apiClient.post('/coupons', data: coupon.toJson());
  }

  Future<void> updateCoupon(CouponModel coupon) async {
    await _apiClient.put('/coupons/${coupon.id}', data: coupon.toJson());
  }

  Future<void> deleteCoupon(String couponId) async {
    await _apiClient.delete('/coupons/$couponId');
  }

  List<T> _mapList<T>(dynamic data, T Function(Map<String, dynamic>) fromJson) {
    final list = data as List<dynamic>? ?? <dynamic>[];
    return list
        .map((item) => fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
