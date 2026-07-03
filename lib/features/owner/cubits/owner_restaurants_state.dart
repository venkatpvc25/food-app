part of '../screens.dart';

class OwnerRestaurantsState extends Equatable {
  const OwnerRestaurantsState({
    this.status = OwnerViewStatus.initial,
    this.restaurants = const [],
    this.errorMessage,
  });

  final OwnerViewStatus status;
  final List<RestaurantModel> restaurants;
  final String? errorMessage;

  OwnerRestaurantsState copyWith({
    OwnerViewStatus? status,
    List<RestaurantModel>? restaurants,
    String? errorMessage,
  }) {
    return OwnerRestaurantsState(
      status: status ?? this.status,
      restaurants: restaurants ?? this.restaurants,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, restaurants, errorMessage];
}
