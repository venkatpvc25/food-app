part of '../screens.dart';

class RestaurantListState extends Equatable {
  const RestaurantListState({
    this.status = ViewStatus.initial,
    this.restaurants = const [],
    this.search = '',
    this.errorMessage,
  });

  final ViewStatus status;
  final List<RestaurantModel> restaurants;
  final String search;
  final String? errorMessage;

  RestaurantListState copyWith({
    ViewStatus? status,
    List<RestaurantModel>? restaurants,
    String? search,
    String? errorMessage,
  }) {
    return RestaurantListState(
      status: status ?? this.status,
      restaurants: restaurants ?? this.restaurants,
      search: search ?? this.search,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, restaurants, search, errorMessage];
}
