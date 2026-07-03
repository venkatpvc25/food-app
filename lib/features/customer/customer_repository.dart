import 'dart:convert';

import '../../core/logging/app_logger.dart';
import '../../core/models/app_models.dart';
import '../../core/network/api_client.dart';
import '../../core/notifications/push_notification_service.dart';
import '../../core/storage/token_storage.dart';
import 'models/guest_checkout_otp_response.dart';

class CustomerRepository {
  CustomerRepository({
    required ApiClient apiClient,
    required TokenStorage tokenStorage,
    PushNotificationService? pushNotificationService,
  }) : _apiClient = apiClient,
       _tokenStorage = tokenStorage,
       _pushNotificationService = pushNotificationService;

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;
  final PushNotificationService? _pushNotificationService;

  bool get isAuthenticated => (_tokenStorage.accessToken?.isNotEmpty ?? false);

  Future<List<RestaurantModel>> listRestaurants({String? search}) async {
    final data = await _apiClient.get(
      '/restaurants',
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return _mapList(data, RestaurantModel.fromJson);
  }

  Future<RestaurantModel> restaurantDetail(String restaurantId) async {
    final data = await _apiClient.get('/restaurants/$restaurantId');
    return RestaurantModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<List<CategoryModel>> restaurantCategories(String restaurantId) async {
    final data = await _apiClient.get('/restaurants/$restaurantId/categories');
    return _mapList(data, CategoryModel.fromJson);
  }

  Future<List<MenuItemModel>> restaurantMenu(
    String restaurantId, {
    String? categoryId,
  }) async {
    final data = await _apiClient.get(
      '/restaurants/$restaurantId/menu',
      queryParameters: {
        if (categoryId != null && categoryId.isNotEmpty)
          'categoryId': categoryId,
      },
    );
    return _mapList(data, MenuItemModel.fromJson);
  }

  Future<CartModel> getCart() async {
    if (!isAuthenticated) {
      return readGuestCart();
    }
    final data = await _apiClient.get('/cart');
    if (data == null || data == '') {
      return const CartModel.empty();
    }
    return CartModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<CartModel> addCartItem({
    required String restaurantId,
    required String restaurantName,
    required String menuItemName,
    required double price,
    required String menuItemId,
    required int quantity,
    bool replaceExisting = false,
  }) async {
    if (!isAuthenticated) {
      final cart = await readGuestCart();
      CartModel nextCart = cart;
      if (cart.restaurantId.isNotEmpty &&
          cart.restaurantId != restaurantId &&
          !replaceExisting) {
        throw Exception('MIXED_RESTAURANT_ITEMS');
      }
      if (replaceExisting || cart.restaurantId != restaurantId) {
        nextCart = CartModel(
          id: 'guest-cart',
          restaurantId: restaurantId,
          restaurantName: restaurantName,
          items: const [],
          subtotal: 0,
        );
      }
      final existingIndex = nextCart.items.indexWhere(
        (item) => item.menuItemId == menuItemId,
      );
      final updatedItems = [...nextCart.items];
      if (existingIndex >= 0) {
        final current = updatedItems[existingIndex];
        final newQuantity = current.quantity + quantity;
        updatedItems[existingIndex] = current.copyWith(
          quantity: newQuantity,
          lineTotal: current.price * newQuantity,
        );
      } else {
        updatedItems.add(
          CartItemModel(
            id: menuItemId,
            menuItemId: menuItemId,
            name: menuItemName,
            price: price,
            quantity: quantity,
            lineTotal: price * quantity,
          ),
        );
      }
      final next = nextCart.copyWith(
        items: updatedItems,
        subtotal: updatedItems.fold<double>(
          0,
          (sum, item) => sum + item.lineTotal,
        ),
      );
      await saveGuestCart(next);
      return next;
    }
    final data = await _apiClient.post(
      '/cart/items',
      data: {'menuItemId': menuItemId, 'quantity': quantity},
    );
    return CartModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<CartModel> updateCartItem({
    required String cartItemId,
    required int quantity,
  }) async {
    if (!isAuthenticated) {
      final cart = await readGuestCart();
      final updatedItems = cart.items
          .map(
            (item) => item.menuItemId == cartItemId
                ? item.copyWith(
                    quantity: quantity,
                    lineTotal: item.price * quantity,
                  )
                : item,
          )
          .where((item) => item.quantity > 0)
          .toList();
      final next = updatedItems.isEmpty
          ? const CartModel.empty()
          : cart.copyWith(
              items: updatedItems,
              subtotal: updatedItems.fold<double>(
                0,
                (sum, item) => sum + item.lineTotal,
              ),
            );
      await saveGuestCart(next);
      return next;
    }
    final data = await _apiClient.patch(
      '/cart/items/$cartItemId',
      data: {'quantity': quantity},
    );
    return CartModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> removeCartItem(String cartItemId) async {
    if (!isAuthenticated) {
      final cart = await readGuestCart();
      final updatedItems = cart.items
          .where((item) => item.menuItemId != cartItemId)
          .toList();
      if (updatedItems.isEmpty) {
        await clearCart();
        return;
      }
      await saveGuestCart(
        cart.copyWith(
          items: updatedItems,
          subtotal: updatedItems.fold<double>(
            0,
            (sum, item) => sum + item.lineTotal,
          ),
        ),
      );
      return;
    }
    await _apiClient.delete('/cart/items/$cartItemId');
  }

  Future<void> clearCart() async {
    if (!isAuthenticated) {
      await _tokenStorage.clearGuestCart();
      return;
    }
    await _apiClient.delete('/cart');
  }

  Future<List<AddressModel>> listAddresses() async {
    final data = await _apiClient.get('/addresses');
    return _mapList(data, AddressModel.fromJson);
  }

  Future<void> createAddress(AddressModel address) async {
    await _apiClient.post('/addresses', data: address.toJson());
  }

  Future<void> updateAddress(AddressModel address) async {
    await _apiClient.patch('/addresses/${address.id}', data: address.toJson());
  }

  Future<void> deleteAddress(String addressId) async {
    await _apiClient.delete('/addresses/$addressId');
  }

  Future<OrderModel> placeOrder({
    required String addressId,
    required String paymentMethod,
    required String notes,
    required String couponCode,
    required double deliveryTipAmount,
  }) async {
    final data = await _apiClient.post(
      '/orders',
      data: {
        'addressId': addressId,
        if (couponCode.isNotEmpty) 'couponCode': couponCode,
        'deliveryTipAmount': deliveryTipAmount,
        'notes': notes,
      },
    );
    return OrderModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<OrderModel> verifyRazorpayPayment({
    required String orderId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final data = await _apiClient.post(
      '/orders/$orderId/payment/razorpay/verify',
      data: {
        'razorpayOrderId': razorpayOrderId,
        'razorpayPaymentId': razorpayPaymentId,
        'razorpaySignature': razorpaySignature,
      },
    );
    return OrderModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<RazorpayCheckoutModel> createRazorpayPaymentOrder(
    String orderId,
  ) async {
    final data = await _apiClient.post(
      '/orders/$orderId/payment/razorpay/order',
    );
    return RazorpayCheckoutModel.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  Future<GuestCheckoutOtpResponse> requestGuestCheckoutOtp({
    required String phone,
  }) async {
    final data = await _apiClient.post(
      '/orders/guest-checkout/otp',
      data: {'phone': phone},
    );
    return GuestCheckoutOtpResponse.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  Future<GuestCheckoutResult> guestCheckout({
    required String phone,
    required String verificationCode,
    required AddressModel address,
    required CartModel cart,
    required String paymentMethod,
    required String notes,
    required String couponCode,
    required double deliveryTipAmount,
  }) async {
    final data = await _apiClient.post(
      '/orders/guest-checkout',
      data: {
        'phone': phone,
        'verificationCode': verificationCode,
        'address': {
          'title': address.title,
          'addressLine1': address.addressLine1,
          'addressLine2': address.addressLine2,
          'city': address.city,
          'state': address.state,
          'latitude': null,
          'longitude': null,
          'defaultAddress': address.defaultAddress,
        },
        'items': cart.items
            .map(
              (item) => {
                'menuItemId': item.menuItemId,
                'quantity': item.quantity,
              },
            )
            .toList(),
        if (couponCode.isNotEmpty) 'couponCode': couponCode,
        'deliveryTipAmount': deliveryTipAmount,
        'notes': notes,
      },
    );
    final result = GuestCheckoutResult.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
    await _tokenStorage.saveSession(result.session);
    await _pushNotificationService?.registerCurrentDeviceToken();
    await _tokenStorage.clearGuestCart();
    AppLogger.info(
      'Guest checkout completed and tokens stored',
      name: 'customer.checkout',
    );
    return result;
  }

  Future<List<OrderModel>> listOrders() async {
    final data = await _apiClient.get('/orders');
    return _mapList(data, OrderModel.fromJson);
  }

  Future<OrderModel> orderDetail(String orderId) async {
    final data = await _apiClient.get('/orders/$orderId');
    return OrderModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> cancelOrder(String orderId) async {
    await _apiClient.post('/orders/$orderId/cancel');
  }

  Future<CouponPreviewModel> previewCoupon({
    required String code,
    required String restaurantId,
    required double subtotal,
  }) async {
    final data = await _apiClient.post(
      '/coupons/preview',
      data: {'code': code, 'restaurantId': restaurantId, 'subtotal': subtotal},
    );
    return CouponPreviewModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> rateRestaurant({
    required String orderId,
    required int rating,
    required String comment,
  }) async {
    await _apiClient.post(
      '/ratings/orders/$orderId/restaurant',
      data: {'rating': rating, 'comment': comment},
    );
  }

  Future<List<CouponModel>> listAvailableCoupons({String? restaurantId}) async {
    final data = await _apiClient.get(
      '/coupons/available',
      queryParameters: {
        if (restaurantId != null && restaurantId.isNotEmpty)
          'restaurantId': restaurantId,
      },
    );
    return _mapList(data, CouponModel.fromJson);
  }

  Future<void> rateMenuItem({
    required String orderId,
    required String menuItemId,
    required int rating,
    required String comment,
  }) async {
    await _apiClient.post(
      '/ratings/orders/$orderId/menu-items/$menuItemId',
      data: {'rating': rating, 'comment': comment},
    );
  }

  Future<void> rateDeliveryPartner({
    required String orderId,
    required int rating,
    required String comment,
  }) async {
    await _apiClient.post(
      '/ratings/orders/$orderId/delivery-partner',
      data: {'rating': rating, 'comment': comment},
    );
  }

  Future<List<NotificationModel>> listNotifications() async {
    final data = await _apiClient.get('/notifications');
    return _mapList(data, NotificationModel.fromJson);
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _apiClient.patch('/notifications/$notificationId/read');
  }

  Future<CartModel> readGuestCart() async {
    final rawCart = _tokenStorage.readGuestCart();
    if (rawCart == null || rawCart.isEmpty) {
      return const CartModel.empty();
    }
    final json = jsonDecode(rawCart);
    if (json is! Map<String, dynamic>) {
      return const CartModel.empty();
    }
    return CartModel.fromJson(json);
  }

  Future<void> saveGuestCart(CartModel cart) async {
    await _tokenStorage.saveGuestCart(jsonEncode(cart.toJson()));
  }

  List<T> _mapList<T>(dynamic data, T Function(Map<String, dynamic>) fromJson) {
    final list = data as List<dynamic>? ?? <dynamic>[];
    return list
        .map((item) => fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
