part of '../screens.dart';

class DeliveryOrdersState extends Equatable {
  const DeliveryOrdersState({
    this.status = DeliveryViewStatus.initial,
    this.dashboard = const DeliveryDashboardModel.empty(),
    this.availableOrders = const [],
    this.myOrders = const [],
    this.errorMessage,
  });

  final DeliveryViewStatus status;
  final DeliveryDashboardModel dashboard;
  final List<OrderModel> availableOrders;
  final List<OrderModel> myOrders;
  final String? errorMessage;

  DeliveryOrdersState copyWith({
    DeliveryViewStatus? status,
    DeliveryDashboardModel? dashboard,
    List<OrderModel>? availableOrders,
    List<OrderModel>? myOrders,
    String? errorMessage,
  }) {
    return DeliveryOrdersState(
      status: status ?? this.status,
      dashboard: dashboard ?? this.dashboard,
      availableOrders: availableOrders ?? this.availableOrders,
      myOrders: myOrders ?? this.myOrders,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    dashboard,
    availableOrders,
    myOrders,
    errorMessage,
  ];
}
