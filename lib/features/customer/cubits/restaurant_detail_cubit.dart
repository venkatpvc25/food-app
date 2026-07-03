part of '../screens.dart';

class RestaurantDetailCubit extends Cubit<RestaurantDetailState> {
  RestaurantDetailCubit({required CustomerRepository repository})
    : _repository = repository,
      super(const RestaurantDetailState());

  final CustomerRepository _repository;

  Future<void> load(
    String restaurantId, {
    String? categoryId,
    RestaurantModel? restaurant,
  }) async {
    emit(state.copyWith(status: ViewStatus.loading, errorMessage: null));
    try {
      final categories = await _repository.restaurantCategories(restaurantId);
      final menuItems = await _repository.restaurantMenu(
        restaurantId,
        categoryId: categoryId,
      );
      final coupons = await _repository.listAvailableCoupons(
        restaurantId: restaurantId,
      );
      emit(
        state.copyWith(
          status: ViewStatus.success,
          restaurant: restaurant,
          categories: categories,
          menuItems: menuItems,
          coupons: coupons,
          selectedCategoryId: categoryId,
        ),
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
