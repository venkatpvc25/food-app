part of '../screens.dart';

class OwnerCatalogState extends Equatable {
  const OwnerCatalogState({
    this.status = OwnerViewStatus.initial,
    this.categories = const [],
    this.menuItems = const [],
    this.errorMessage,
  });

  final OwnerViewStatus status;
  final List<CategoryModel> categories;
  final List<MenuItemModel> menuItems;
  final String? errorMessage;

  OwnerCatalogState copyWith({
    OwnerViewStatus? status,
    List<CategoryModel>? categories,
    List<MenuItemModel>? menuItems,
    String? errorMessage,
  }) {
    return OwnerCatalogState(
      status: status ?? this.status,
      categories: categories ?? this.categories,
      menuItems: menuItems ?? this.menuItems,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, categories, menuItems, errorMessage];
}
