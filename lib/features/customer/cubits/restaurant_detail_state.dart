part of '../screens.dart';

class RestaurantDetailState extends Equatable {
  const RestaurantDetailState({
    this.status = ViewStatus.initial,
    this.restaurant,
    this.categories = const [],
    this.menuItems = const [],
    this.coupons = const [],
    this.selectedCategoryId,
    this.errorMessage,
  });

  final ViewStatus status;
  final RestaurantModel? restaurant;
  final List<CategoryModel> categories;
  final List<MenuItemModel> menuItems;
  final List<CouponModel> coupons;
  final String? selectedCategoryId;
  final String? errorMessage;

  RestaurantDetailState copyWith({
    ViewStatus? status,
    RestaurantModel? restaurant,
    List<CategoryModel>? categories,
    List<MenuItemModel>? menuItems,
    List<CouponModel>? coupons,
    String? selectedCategoryId,
    String? errorMessage,
  }) {
    return RestaurantDetailState(
      status: status ?? this.status,
      restaurant: restaurant ?? this.restaurant,
      categories: categories ?? this.categories,
      menuItems: menuItems ?? this.menuItems,
      coupons: coupons ?? this.coupons,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    restaurant,
    categories,
    menuItems,
    coupons,
    selectedCategoryId,
    errorMessage,
  ];
}
