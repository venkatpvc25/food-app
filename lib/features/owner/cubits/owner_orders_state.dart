part of '../screens.dart';

class OwnerOrdersState extends Equatable {
  const OwnerOrdersState({
    this.status = OwnerViewStatus.initial,
    this.orders = const [],
    this.errorMessage,
  });

  final OwnerViewStatus status;
  final List<OrderModel> orders;
  final String? errorMessage;

  OwnerOrdersState copyWith({
    OwnerViewStatus? status,
    List<OrderModel>? orders,
    String? errorMessage,
  }) {
    return OwnerOrdersState(
      status: status ?? this.status,
      orders: orders ?? this.orders,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, orders, errorMessage];
}
