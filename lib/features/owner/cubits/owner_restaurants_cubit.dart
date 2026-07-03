part of '../screens.dart';

class OwnerRestaurantsCubit extends Cubit<OwnerRestaurantsState> {
  OwnerRestaurantsCubit({required OwnerRepository repository})
    : _repository = repository,
      super(const OwnerRestaurantsState());

  final OwnerRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: OwnerViewStatus.loading, errorMessage: null));
    try {
      final restaurants = await _repository.myRestaurants();
      emit(
        state.copyWith(
          status: OwnerViewStatus.success,
          restaurants: restaurants,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: OwnerViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> save(RestaurantModel restaurant) async {
    if (restaurant.id.isEmpty) {
      await _repository.createRestaurant(restaurant);
    } else {
      await _repository.updateRestaurant(restaurant);
    }
    await load();
  }

  Future<void> delete(String restaurantId) async {
    await _repository.deleteRestaurant(restaurantId);
    await load();
  }
}
