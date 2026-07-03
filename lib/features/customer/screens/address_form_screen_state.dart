part of '../screens.dart';

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _line1Controller;
  late final TextEditingController _line2Controller;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;
  bool _defaultAddress = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _line1Controller = TextEditingController(
      text: existing?.addressLine1 ?? '',
    );
    _line2Controller = TextEditingController(
      text: existing?.addressLine2 ?? '',
    );
    _cityController = TextEditingController(text: existing?.city ?? '');
    _stateController = TextEditingController(text: existing?.state ?? '');
    _latController = TextEditingController(
      text: existing?.latitude.toString() ?? '12.9716',
    );
    _lngController = TextEditingController(
      text: existing?.longitude.toString() ?? '77.5946',
    );
    _defaultAddress = existing?.defaultAddress ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _line1Controller.dispose();
    _line2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add address' : 'Edit address'),
        actions: const [_CustomerCartAction()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _textField(_titleController, 'Title'),
              const SizedBox(height: 16),
              _textField(_line1Controller, 'Address line 1'),
              const SizedBox(height: 16),
              _textField(_line2Controller, 'Address line 2'),
              const SizedBox(height: 16),
              _textField(_cityController, 'City'),
              const SizedBox(height: 16),
              _textField(_stateController, 'State'),
              const SizedBox(height: 16),
              _textField(
                _latController,
                'Latitude',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              _textField(
                _lngController,
                'Longitude',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _defaultAddress,
                onChanged: (value) => setState(() => _defaultAddress = value),
                title: const Text('Set as default address'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                child: const Text('Save address'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label),
      validator: (value) =>
          (value == null || value.isEmpty) ? 'Required' : null,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final cubit = context.read<AddressCubit>();
    await cubit.save(
      AddressModel(
        id: widget.existing?.id ?? '',
        title: _titleController.text.trim(),
        addressLine1: _line1Controller.text.trim(),
        addressLine2: _line2Controller.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        latitude: double.tryParse(_latController.text.trim()) ?? 0,
        longitude: double.tryParse(_lngController.text.trim()) ?? 0,
        defaultAddress: _defaultAddress,
      ),
    );
    if (mounted) {
      if (cubit.state.status == ViewStatus.failure) {
        showErrorSnackBar(
          context,
          cubit.state.errorMessage ?? 'Failed to save address.',
        );
        return;
      }
      showSuccessSnackBar(context, 'Address saved.');
      Navigator.of(context).pop();
    }
  }
}
