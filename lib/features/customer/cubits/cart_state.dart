part of '../screens.dart';

class CartState extends Equatable {
  const CartState({
    this.status = ViewStatus.initial,
    this.cart = const CartModel.empty(),
    this.errorMessage,
  });

  final ViewStatus status;
  final CartModel cart;
  final String? errorMessage;

  CartState copyWith({
    ViewStatus? status,
    CartModel? cart,
    String? errorMessage,
  }) {
    return CartState(
      status: status ?? this.status,
      cart: cart ?? this.cart,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, cart, errorMessage];
}
