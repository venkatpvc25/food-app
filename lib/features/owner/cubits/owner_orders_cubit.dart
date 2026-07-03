part of '../screens.dart';

class OwnerOrdersCubit extends Cubit<OwnerOrdersState> {
  OwnerOrdersCubit({required OwnerRepository repository})
    : _repository = repository,
      super(const OwnerOrdersState());

  final OwnerRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: OwnerViewStatus.loading, errorMessage: null));
    try {
      final orders = await _repository.restaurantOrders();
      emit(state.copyWith(status: OwnerViewStatus.success, orders: orders));
    } catch (error) {
      emit(
        state.copyWith(
          status: OwnerViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> updateStatus(String orderId, String status) async {
    await _repository.updateOrderStatus(orderId, status);
    await load();
  }
}
