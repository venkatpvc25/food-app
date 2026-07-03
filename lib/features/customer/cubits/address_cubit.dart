part of '../screens.dart';

class AddressCubit extends Cubit<AddressState> {
  AddressCubit({required CustomerRepository repository})
    : _repository = repository,
      super(const AddressState());

  final CustomerRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: ViewStatus.loading, errorMessage: null));
    try {
      final addresses = await _repository.listAddresses();
      emit(state.copyWith(status: ViewStatus.success, addresses: addresses));
    } catch (error) {
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> save(AddressModel address) async {
    try {
      if (address.id.isEmpty) {
        await _repository.createAddress(address);
      } else {
        await _repository.updateAddress(address);
      }
      await load();
    } catch (error) {
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> delete(String addressId) async {
    try {
      await _repository.deleteAddress(addressId);
      await load();
    } catch (error) {
      emit(
        state.copyWith(
          status: ViewStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }
}
