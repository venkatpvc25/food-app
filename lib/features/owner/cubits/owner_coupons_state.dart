part of '../screens.dart';

class OwnerCouponsState extends Equatable {
  const OwnerCouponsState({
    this.status = OwnerViewStatus.initial,
    this.coupons = const [],
    this.errorMessage,
    this.restaurantId = '',
  });

  final OwnerViewStatus status;
  final List<CouponModel> coupons;
  final String? errorMessage;
  final String restaurantId;

  OwnerCouponsState copyWith({
    OwnerViewStatus? status,
    List<CouponModel>? coupons,
    String? errorMessage,
    String? restaurantId,
  }) {
    return OwnerCouponsState(
      status: status ?? this.status,
      coupons: coupons ?? this.coupons,
      errorMessage: errorMessage,
      restaurantId: restaurantId ?? this.restaurantId,
    );
  }

  @override
  List<Object?> get props => [status, coupons, errorMessage, restaurantId];
}
