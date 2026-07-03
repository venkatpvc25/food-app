part of '../screens.dart';

class OwnerCouponsCubit extends Cubit<OwnerCouponsState> {
  OwnerCouponsCubit({required OwnerRepository repository})
    : _repository = repository,
      super(const OwnerCouponsState());

  final OwnerRepository _repository;

  Future<void> load(String restaurantId) async {
    emit(
      state.copyWith(
        status: OwnerViewStatus.loading,
        errorMessage: null,
        restaurantId: restaurantId,
      ),
    );
    try {
      final coupons = await _repository.coupons(restaurantId: restaurantId);
      emit(state.copyWith(status: OwnerViewStatus.success, coupons: coupons));
    } catch (error) {
      emit(
        state.copyWith(
          status: OwnerViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> save(CouponModel coupon) async {
    if (coupon.id.isEmpty) {
      await _repository.createCoupon(coupon);
    } else {
      await _repository.updateCoupon(coupon);
    }
    await load(coupon.restaurantId);
  }

  Future<void> delete(CouponModel coupon) async {
    await _repository.deleteCoupon(coupon.id);
    await load(coupon.restaurantId);
  }
}
