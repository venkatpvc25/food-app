part of '../screens.dart';

class CheckoutState extends Equatable {
  const CheckoutState({
    this.status = ViewStatus.initial,
    this.successMessage,
    this.errorMessage,
    this.order,
    this.awaitingPayment = false,
    this.couponPreview,
    this.couponCode = '',
    this.couponBusy = false,
  });

  final ViewStatus status;
  final String? successMessage;
  final String? errorMessage;
  final OrderModel? order;
  final bool awaitingPayment;
  final CouponPreviewModel? couponPreview;
  final String couponCode;
  final bool couponBusy;

  CheckoutState copyWith({
    ViewStatus? status,
    String? successMessage,
    String? errorMessage,
    OrderModel? order,
    bool? awaitingPayment,
    CouponPreviewModel? couponPreview,
    bool clearCouponPreview = false,
    String? couponCode,
    bool? couponBusy,
  }) {
    return CheckoutState(
      status: status ?? this.status,
      successMessage: successMessage,
      errorMessage: errorMessage,
      order: order ?? this.order,
      awaitingPayment: awaitingPayment ?? this.awaitingPayment,
      couponPreview: clearCouponPreview
          ? null
          : couponPreview ?? this.couponPreview,
      couponCode: couponCode ?? this.couponCode,
      couponBusy: couponBusy ?? this.couponBusy,
    );
  }

  @override
  List<Object?> get props => [
    status,
    successMessage,
    errorMessage,
    order,
    awaitingPayment,
    couponPreview,
    couponCode,
    couponBusy,
  ];
}
