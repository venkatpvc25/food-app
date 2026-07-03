part of '../screens.dart';

class _MenuItemFormScreenState extends State<MenuItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _imageController;
  late final TextEditingController _orderController;
  bool _veg = true;
  bool _available = true;
  bool _saving = false;
  String? _categoryId;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.existing?.description ?? '',
    );
    _priceController = TextEditingController(
      text: widget.existing?.price.toString() ?? '',
    );
    _imageController = TextEditingController(
      text: widget.existing?.imageUrl ?? '',
    );
    _orderController = TextEditingController(
      text: '${widget.existing?.displayOrder ?? 1}',
    );
    _veg = widget.existing?.veg ?? true;
    _available = widget.existing?.available ?? true;
    _categoryId = widget.existing?.categoryId;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          OwnerCatalogCubit(repository: context.read<OwnerRepository>())
            ..load(widget.restaurant.id),
      child: Builder(
        builder: (context) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                widget.existing == null ? 'Add menu item' : 'Edit menu item',
              ),
            ),
            body: BlocConsumer<OwnerCatalogCubit, OwnerCatalogState>(
              listener: (context, state) {
                if ((_categoryId == null || _categoryId!.isEmpty) &&
                    state.categories.isNotEmpty) {
                  setState(() => _categoryId = state.categories.first.id);
                }
              },
              builder: (context, state) {
                final selectedCategoryId =
                    _categoryId ?? state.categories.firstOrNull?.id;
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: selectedCategoryId,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                          ),
                          items: state.categories
                              .map(
                                (category) => DropdownMenuItem(
                                  value: category.id,
                                  child: Text(category.name),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _categoryId = value),
                          validator: (value) => (value == null || value.isEmpty)
                              ? 'Add a category before saving menu items'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        _field(_nameController, 'Name'),
                        const SizedBox(height: 16),
                        _field(_descriptionController, 'Description'),
                        const SizedBox(height: 16),
                        _field(_priceController, 'Price', TextInputType.number),
                        const SizedBox(height: 16),
                        _field(_imageController, 'Image URL'),
                        const SizedBox(height: 16),
                        _field(
                          _orderController,
                          'Display order',
                          TextInputType.number,
                        ),
                        SwitchListTile(
                          value: _veg,
                          onChanged: (value) => setState(() => _veg = value),
                          title: const Text('Vegetarian'),
                          contentPadding: EdgeInsets.zero,
                        ),
                        SwitchListTile(
                          value: _available,
                          onChanged: (value) =>
                              setState(() => _available = value),
                          title: const Text('Available'),
                          contentPadding: EdgeInsets.zero,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _saving
                              ? null
                              : () async {
                                  final categoryId =
                                      _categoryId ??
                                      state.categories.firstOrNull?.id;
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }
                                  if (categoryId == null ||
                                      categoryId.isEmpty) {
                                    showErrorSnackBar(
                                      context,
                                      'Add a category before saving menu items.',
                                    );
                                    return;
                                  }
                                  final item = MenuItemModel(
                                    id: widget.existing?.id ?? '',
                                    categoryId: categoryId,
                                    name: _nameController.text.trim(),
                                    description: _descriptionController.text
                                        .trim(),
                                    price:
                                        double.tryParse(
                                          _priceController.text.trim(),
                                        ) ??
                                        0,
                                    imageUrl: _imageController.text.trim(),
                                    veg: _veg,
                                    available: _available,
                                    displayOrder:
                                        int.tryParse(
                                          _orderController.text.trim(),
                                        ) ??
                                        1,
                                    averageRating:
                                        widget.existing?.averageRating ?? 0,
                                    ratingCount:
                                        widget.existing?.ratingCount ?? 0,
                                  );
                                  try {
                                    setState(() => _saving = true);
                                    await context
                                        .read<OwnerCatalogCubit>()
                                        .saveMenuItem(
                                          widget.restaurant.id,
                                          item,
                                        );
                                    if (context.mounted) {
                                      showSuccessSnackBar(
                                        context,
                                        'Menu item saved.',
                                      );
                                      Navigator.of(context).pop();
                                    }
                                  } catch (error) {
                                    if (context.mounted) {
                                      showErrorSnackBar(
                                        context,
                                        error.toString(),
                                      );
                                    }
                                  } finally {
                                    if (mounted) {
                                      setState(() => _saving = false);
                                    }
                                  }
                                },
                          child: Text(_saving ? 'Saving...' : 'Save menu item'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, [
    TextInputType type = TextInputType.text,
  ]) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      decoration: InputDecoration(labelText: label),
      validator: (value) =>
          (value == null || value.isEmpty) ? 'Required' : null,
    );
  }
}
