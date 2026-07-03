part of '../screens.dart';

class CustomerCouponsCubit extends Cubit<CustomerCouponsState> {
  CustomerCouponsCubit({required CustomerRepository repository})
    : _repository = repository,
      super(const CustomerCouponsState());

  final CustomerRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: ViewStatus.loading, errorMessage: null));
    try {
      final coupons = await _repository.listAvailableCoupons();
      emit(state.copyWith(status: ViewStatus.success, coupons: coupons));
    } catch (error) {
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  void selectCoupon(String code) {
    emit(state.copyWith(selectedCouponCode: code.trim().toUpperCase()));
  }
}
