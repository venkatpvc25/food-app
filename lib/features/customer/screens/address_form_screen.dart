part of '../screens.dart';

class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({super.key, this.existing});

  final AddressModel? existing;

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}
