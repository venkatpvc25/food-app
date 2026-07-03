part of '../screens.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit({required CustomerRepository repository})
    : _repository = repository,
      super(const CartState());

  final CustomerRepository _repository;

  Future<void> load() async {
    AppLogger.info('Loading cart', name: 'customer.cart');
    emit(state.copyWith(status: ViewStatus.loading, errorMessage: null));
    try {
      final cart = await _repository.getCart();
      emit(state.copyWith(status: ViewStatus.success, cart: cart));
      AppLogger.info(
        'Cart loaded with ${cart.items.length} items',
        name: 'customer.cart',
      );
    } catch (error) {
      AppLogger.error('Cart load failed', name: 'customer.cart', error: error);
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> addMenuItem({
    required String restaurantId,
    required String restaurantName,
    required MenuItemModel item,
    bool replaceExisting = false,
  }) async {
    AppLogger.info('Adding item to cart: ${item.id}', name: 'customer.cart');
    emit(state.copyWith(status: ViewStatus.loading, errorMessage: null));
    try {
      final cart = await _repository.addCartItem(
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        menuItemName: item.name,
        price: item.price,
        menuItemId: item.id,
        quantity: 1,
        replaceExisting: replaceExisting,
      );
      emit(state.copyWith(status: ViewStatus.success, cart: cart));
      AppLogger.info(
        'Item added, cart now has ${cart.items.length} items',
        name: 'customer.cart',
      );
    } catch (error) {
      AppLogger.error(
        'Add to cart failed',
        name: 'customer.cart',
        error: error,
      );
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> updateItem(String cartItemId, int quantity) async {
    if (quantity <= 0) {
      await removeItem(cartItemId);
      return;
    }
    AppLogger.info(
      'Updating cart item $cartItemId to quantity $quantity',
      name: 'customer.cart',
    );
    emit(state.copyWith(status: ViewStatus.loading, errorMessage: null));
    try {
      final cart = await _repository.updateCartItem(
        cartItemId: cartItemId,
        quantity: quantity,
      );
      emit(state.copyWith(status: ViewStatus.success, cart: cart));
      AppLogger.info('Cart item updated', name: 'customer.cart');
    } catch (error) {
      AppLogger.error(
        'Cart update failed',
        name: 'customer.cart',
        error: error,
      );
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> removeItem(String cartItemId) async {
    AppLogger.info('Removing cart item $cartItemId', name: 'customer.cart');
    emit(state.copyWith(status: ViewStatus.loading, errorMessage: null));
    try {
      await _repository.removeCartItem(cartItemId);
      await load();
    } catch (error) {
      AppLogger.error(
        'Cart item removal failed',
        name: 'customer.cart',
        error: error,
      );
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> clear() async {
    AppLogger.info('Clearing cart', name: 'customer.cart');
    emit(state.copyWith(status: ViewStatus.loading, errorMessage: null));
    try {
      await _repository.clearCart();
      emit(
        state.copyWith(
          status: ViewStatus.success,
          cart: const CartModel.empty(),
        ),
      );
      AppLogger.info('Cart cleared', name: 'customer.cart');
    } catch (error) {
      AppLogger.error('Cart clear failed', name: 'customer.cart', error: error);
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
