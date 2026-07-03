part of '../screens.dart';

class RestaurantListCubit extends Cubit<RestaurantListState> {
  RestaurantListCubit({required CustomerRepository repository})
    : _repository = repository,
      super(const RestaurantListState());

  final CustomerRepository _repository;

  Future<void> load({String search = ''}) async {
    emit(
      state.copyWith(
        status: ViewStatus.loading,
        search: search,
        errorMessage: null,
      ),
    );
    try {
      final restaurants = await _repository.listRestaurants(search: search);
      emit(
        state.copyWith(status: ViewStatus.success, restaurants: restaurants),
      );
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
