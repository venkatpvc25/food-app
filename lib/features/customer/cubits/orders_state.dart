part of '../screens.dart';

class OrdersState extends Equatable {
  const OrdersState({
    this.status = ViewStatus.initial,
    this.orders = const [],
    this.errorMessage,
  });

  final ViewStatus status;
  final List<OrderModel> orders;
  final String? errorMessage;

  OrdersState copyWith({
    ViewStatus? status,
    List<OrderModel>? orders,
    String? errorMessage,
  }) {
    return OrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, orders, errorMessage];
}
