part of '../screens.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit({required CustomerRepository repository})
    : _repository = repository,
      super(const OrdersState());

  final CustomerRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: ViewStatus.loading, errorMessage: null));
    try {
      final orders = await _repository.listOrders();
      emit(state.copyWith(status: ViewStatus.success, orders: orders));
    } catch (error) {
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
