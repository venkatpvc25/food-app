part of '../screens.dart';

class _RestaurantFormScreenState extends State<RestaurantFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _imageController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;
  late final TextEditingController _razorpayLinkedAccountController;
  bool _open = true;

  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    _nameController = TextEditingController(text: item?.name ?? '');
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    _imageController = TextEditingController(text: item?.imageUrl ?? '');
    _phoneController = TextEditingController(text: item?.phone ?? '');
    _addressController = TextEditingController(text: item?.address ?? '');
    _latitudeController = TextEditingController(
      text: item?.latitude.toString() ?? '12.9716',
    );
    _longitudeController = TextEditingController(
      text: item?.longitude.toString() ?? '77.5946',
    );
    _razorpayLinkedAccountController = TextEditingController(
      text: item?.razorpayLinkedAccountId ?? '',
    );
    _open = item?.open ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _imageController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _razorpayLinkedAccountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? 'Create restaurant' : 'Edit restaurant',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field(_nameController, 'Name'),
              const SizedBox(height: 16),
              _field(_descriptionController, 'Description'),
              const SizedBox(height: 16),
              _field(_imageController, 'Image URL'),
              const SizedBox(height: 16),
              _field(_phoneController, 'Phone'),
              const SizedBox(height: 16),
              _field(_addressController, 'Address'),
              const SizedBox(height: 16),
              _field(_latitudeController, 'Latitude', TextInputType.number),
              const SizedBox(height: 16),
              _field(_longitudeController, 'Longitude', TextInputType.number),
              const SizedBox(height: 16),
              _field(
                _razorpayLinkedAccountController,
                'Razorpay linked account ID',
                TextInputType.text,
                false,
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Open for orders'),
                value: _open,
                onChanged: (value) => setState(() => _open = value),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                child: const Text('Save restaurant'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, [
    TextInputType type = TextInputType.text,
    bool isRequired = true,
  ]) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      decoration: InputDecoration(labelText: label),
      validator: isRequired
          ? (value) => (value == null || value.isEmpty) ? 'Required' : null
          : null,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    try {
      await context.read<OwnerRestaurantsCubit>().save(
        RestaurantModel(
          id: widget.existing?.id ?? '',
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim(),
          imageUrl: _imageController.text.trim(),
          phone: _phoneController.text.trim(),
          address: _addressController.text.trim(),
          latitude: double.tryParse(_latitudeController.text.trim()) ?? 0,
          longitude: double.tryParse(_longitudeController.text.trim()) ?? 0,
          open: _open,
          razorpayLinkedAccountId: _razorpayLinkedAccountController.text.trim(),
          averageRating: widget.existing?.averageRating ?? 0,
          ratingCount: widget.existing?.ratingCount ?? 0,
        ),
      );
      if (mounted) {
        showSuccessSnackBar(context, 'Restaurant saved.');
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        showErrorSnackBar(context, error.toString());
      }
    }
  }
}
