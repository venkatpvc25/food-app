part of '../screens.dart';

class OwnerCatalogCubit extends Cubit<OwnerCatalogState> {
  OwnerCatalogCubit({required OwnerRepository repository})
    : _repository = repository,
      super(const OwnerCatalogState());

  final OwnerRepository _repository;

  Future<void> load(String restaurantId) async {
    AppLogger.info(
      'Loading owner catalog for restaurant $restaurantId',
      name: 'owner.catalog',
    );
    emit(state.copyWith(status: OwnerViewStatus.loading, errorMessage: null));
    try {
      final categories = await _repository.categories(restaurantId);
      final menuItems = await _repository.menuItems(restaurantId);
      emit(
        state.copyWith(
          status: OwnerViewStatus.success,
          categories: categories,
          menuItems: menuItems,
        ),
      );
      AppLogger.info(
        'Catalog loaded with ${categories.length} categories and ${menuItems.length} items',
        name: 'owner.catalog',
      );
    } catch (error) {
      AppLogger.error(
        'Owner catalog load failed',
        name: 'owner.catalog',
        error: error,
      );
      emit(
        state.copyWith(
          status: OwnerViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> saveCategory(String restaurantId, CategoryModel category) async {
    AppLogger.info(
      '${category.id.isEmpty ? 'Creating' : 'Updating'} category for restaurant $restaurantId',
      name: 'owner.catalog',
    );
    if (category.id.isEmpty) {
      await _repository.createCategory(restaurantId, category);
    } else {
      await _repository.updateCategory(restaurantId, category);
    }
    await load(restaurantId);
  }

  Future<void> deleteCategory(String restaurantId, String categoryId) async {
    AppLogger.info(
      'Deleting category $categoryId for restaurant $restaurantId',
      name: 'owner.catalog',
    );
    await _repository.deleteCategory(restaurantId, categoryId);
    await load(restaurantId);
  }

  Future<void> saveMenuItem(String restaurantId, MenuItemModel item) async {
    AppLogger.info(
      '${item.id.isEmpty ? 'Creating' : 'Updating'} menu item for restaurant $restaurantId',
      name: 'owner.catalog',
    );
    if (item.id.isEmpty) {
      await _repository.createMenuItem(restaurantId, item);
    } else {
      await _repository.updateMenuItem(restaurantId, item);
    }
    await load(restaurantId);
  }

  Future<void> deleteMenuItem(String restaurantId, String menuItemId) async {
    AppLogger.info(
      'Deleting menu item $menuItemId for restaurant $restaurantId',
      name: 'owner.catalog',
    );
    await _repository.deleteMenuItem(restaurantId, menuItemId);
    await load(restaurantId);
  }
}
