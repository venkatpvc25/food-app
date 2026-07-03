part of '../screens.dart';

class AddressState extends Equatable {
  const AddressState({
    this.status = ViewStatus.initial,
    this.addresses = const [],
    this.errorMessage,
  });

  final ViewStatus status;
  final List<AddressModel> addresses;
  final String? errorMessage;

  AddressState copyWith({
    ViewStatus? status,
    List<AddressModel>? addresses,
    String? errorMessage,
  }) {
    return AddressState(
      status: status ?? this.status,
      addresses: addresses ?? this.addresses,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, addresses, errorMessage];
}
