part of '../screens.dart';

class CustomerCouponsState extends Equatable {
  const CustomerCouponsState({
    this.status = ViewStatus.initial,
    this.coupons = const [],
    this.selectedCouponCode = '',
    this.errorMessage,
  });

  final ViewStatus status;
  final List<CouponModel> coupons;
  final String selectedCouponCode;
  final String? errorMessage;

  CustomerCouponsState copyWith({
    ViewStatus? status,
    List<CouponModel>? coupons,
    String? selectedCouponCode,
    String? errorMessage,
  }) {
    return CustomerCouponsState(
      status: status ?? this.status,
      coupons: coupons ?? this.coupons,
      selectedCouponCode: selectedCouponCode ?? this.selectedCouponCode,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    coupons,
    selectedCouponCode,
    errorMessage,
  ];
}
