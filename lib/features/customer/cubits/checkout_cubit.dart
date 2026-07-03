part of '../screens.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit({required CustomerRepository repository})
    : _repository = repository,
      super(const CheckoutState());

  final CustomerRepository _repository;

  Future<void> placeOrder({
    required String addressId,
    required String paymentMethod,
    required String notes,
    required String couponCode,
    required double deliveryTipAmount,
  }) async {
    AppLogger.info(
      'Placing order for address $addressId with $paymentMethod',
      name: 'customer.checkout',
    );
    emit(
      state.copyWith(
        status: ViewStatus.loading,
        errorMessage: null,
        successMessage: null,
        awaitingPayment: false,
      ),
    );
    try {
      final placedOrder = await _repository.placeOrder(
        addressId: addressId,
        paymentMethod: paymentMethod,
        notes: notes,
        couponCode: couponCode,
        deliveryTipAmount: deliveryTipAmount,
      );
      final order = await _orderWithOnlinePayment(placedOrder, paymentMethod);
      final awaitsPayment = _awaitsOnlinePayment(order, paymentMethod);
      emit(
        state.copyWith(
          status: ViewStatus.success,
          successMessage: awaitsPayment
              ? 'Complete Razorpay payment to confirm your order.'
              : 'Order placed successfully.',
          order: order,
          awaitingPayment: awaitsPayment,
        ),
      );
      AppLogger.info('Order placed successfully', name: 'customer.checkout');
    } catch (error) {
      AppLogger.error(
        'Order placement failed',
        name: 'customer.checkout',
        error: error,
      );
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: _checkoutErrorMessage(error, paymentMethod),
          awaitingPayment: false,
        ),
      );
    }
  }

  String _checkoutErrorMessage(Object error, String paymentMethod) {
    final message = error.toString();
    if (paymentMethod == 'ONLINE' &&
        message.contains(
          'Restaurant Razorpay linked account is not configured',
        )) {
      return 'This restaurant is not accepting online payments yet.';
    }
    return message;
  }

  Future<void> verifyRazorpayPayment({
    required String orderId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    AppLogger.info('Verifying Razorpay payment', name: 'customer.checkout');
    emit(
      state.copyWith(
        status: ViewStatus.loading,
        errorMessage: null,
        successMessage: null,
      ),
    );
    try {
      final order = await _repository.verifyRazorpayPayment(
        orderId: orderId,
        razorpayOrderId: razorpayOrderId,
        razorpayPaymentId: razorpayPaymentId,
        razorpaySignature: razorpaySignature,
      );
      emit(
        state.copyWith(
          status: ViewStatus.success,
          successMessage: 'Payment verified. Order placed successfully.',
          order: order,
          awaitingPayment: false,
        ),
      );
    } catch (error) {
      AppLogger.error(
        'Razorpay payment verification failed',
        name: 'customer.checkout',
        error: error,
      );
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
          awaitingPayment: true,
        ),
      );
    }
  }

  Future<void> placeGuestOrder({
    required String phone,
    required String verificationCode,
    required AddressModel address,
    required CartModel cart,
    required String paymentMethod,
    required String notes,
    required String couponCode,
    required double deliveryTipAmount,
  }) async {
    AppLogger.info(
      'Placing guest order for $phone with $paymentMethod',
      name: 'customer.checkout',
    );
    emit(
      state.copyWith(
        status: ViewStatus.loading,
        errorMessage: null,
        successMessage: null,
        awaitingPayment: false,
      ),
    );
    try {
      final result = await _repository.guestCheckout(
        phone: phone,
        verificationCode: verificationCode,
        address: address,
        cart: cart,
        paymentMethod: paymentMethod,
        notes: notes,
        couponCode: couponCode,
        deliveryTipAmount: deliveryTipAmount,
      );
      final order = await _orderWithOnlinePayment(result.order, paymentMethod);
      final awaitsPayment = _awaitsOnlinePayment(order, paymentMethod);
      emit(
        state.copyWith(
          status: ViewStatus.success,
          successMessage: awaitsPayment
              ? 'Complete Razorpay payment to confirm your order.'
              : 'Order placed successfully.',
          order: order,
          awaitingPayment: awaitsPayment,
        ),
      );
      AppLogger.info(
        'Guest order placed successfully',
        name: 'customer.checkout',
      );
    } catch (error) {
      AppLogger.error(
        'Guest order placement failed',
        name: 'customer.checkout',
        error: error,
      );
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
          awaitingPayment: false,
        ),
      );
    }
  }

  Future<OrderModel> _orderWithOnlinePayment(
    OrderModel order,
    String paymentMethod,
  ) async {
    if (paymentMethod != 'ONLINE') {
      return order;
    }
    if (order.razorpayCheckout?.isReady ?? false) {
      return order;
    }
    final checkout = await _repository.createRazorpayPaymentOrder(order.id);
    return order.copyWithRazorpay(checkout);
  }

  bool _awaitsOnlinePayment(OrderModel order, String paymentMethod) {
    return paymentMethod == 'ONLINE' &&
        (order.razorpayCheckout?.isReady ?? false);
  }

  Future<void> previewCoupon({
    required String code,
    required String restaurantId,
    required double subtotal,
  }) async {
    final trimmedCode = code.trim().toUpperCase();
    if (trimmedCode.isEmpty) {
      emit(
        state.copyWith(
          clearCouponPreview: true,
          couponCode: '',
          couponBusy: false,
          errorMessage: null,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        couponBusy: true,
        errorMessage: null,
        clearCouponPreview: true,
      ),
    );
    try {
      final preview = await _repository.previewCoupon(
        code: trimmedCode,
        restaurantId: restaurantId,
        subtotal: subtotal,
      );
      emit(
        state.copyWith(
          couponPreview: preview,
          couponCode: preview.code,
          couponBusy: false,
          successMessage: 'Coupon applied.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
          couponCode: '',
          couponBusy: false,
          clearCouponPreview: true,
        ),
      );
    }
  }

  void clearCoupon() {
    emit(
      state.copyWith(
        clearCouponPreview: true,
        couponCode: '',
        couponBusy: false,
        errorMessage: null,
      ),
    );
  }
}
