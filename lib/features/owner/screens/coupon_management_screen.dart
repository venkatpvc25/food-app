part of '../screens.dart';

class CouponManagementScreen extends StatefulWidget {
  const CouponManagementScreen({super.key});

  @override
  State<CouponManagementScreen> createState() => _CouponManagementScreenState();
}

class _CouponManagementScreenState extends State<CouponManagementScreen> {
  final _codeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _discountValueController = TextEditingController();
  final _maxDiscountController = TextEditingController();
  final _minOrderController = TextEditingController();
  final _validFromController = TextEditingController();
  final _validToController = TextEditingController();
  final _usageLimitController = TextEditingController();
  String _discountType = 'FIXED';
  bool _active = true;
  CouponModel? _editing;
  bool _saving = false;

  @override
  void dispose() {
    _codeController.dispose();
    _descriptionController.dispose();
    _discountValueController.dispose();
    _maxDiscountController.dispose();
    _minOrderController.dispose();
    _validFromController.dispose();
    _validToController.dispose();
    _usageLimitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OwnerRestaurantsCubit, OwnerRestaurantsState>(
      listenWhen: (previous, current) =>
          previous.restaurants != current.restaurants,
      listener: (context, state) => _loadForFirstRestaurant(context, state),
      child: BlocBuilder<OwnerRestaurantsCubit, OwnerRestaurantsState>(
        builder: (context, restaurantsState) {
          if (restaurantsState.status == OwnerViewStatus.loading &&
              restaurantsState.restaurants.isEmpty) {
            return const AppLoader(label: 'Loading restaurants...');
          }
          final restaurant = restaurantsState.restaurants.firstOrNull;
          if (restaurant == null) {
            return const EmptyView(
              title: 'No restaurant yet',
              message: 'Create a restaurant before adding coupons.',
            );
          }
          final couponState = context.watch<OwnerCouponsCubit>().state;
          if (couponState.restaurantId != restaurant.id &&
              couponState.status != OwnerViewStatus.loading) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                context.read<OwnerCouponsCubit>().load(restaurant.id);
              }
            });
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                restaurant.name,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              _buildForm(context, restaurant.id),
              const SizedBox(height: 18),
              if (couponState.status == OwnerViewStatus.loading)
                const AppLoader(label: 'Loading coupons...')
              else if (couponState.status == OwnerViewStatus.failure)
                ErrorView(
                  message:
                      couponState.errorMessage ?? 'Failed to load coupons.',
                  onRetry: () =>
                      context.read<OwnerCouponsCubit>().load(restaurant.id),
                )
              else if (couponState.coupons.isEmpty)
                const EmptyView(
                  title: 'No coupons',
                  message: 'Create a coupon to offer checkout discounts.',
                )
              else
                ...couponState.coupons.map(
                  (coupon) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildCouponTile(context, coupon),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _loadForFirstRestaurant(
    BuildContext context,
    OwnerRestaurantsState state,
  ) {
    final restaurant = state.restaurants.firstOrNull;
    if (restaurant != null) {
      context.read<OwnerCouponsCubit>().load(restaurant.id);
    }
  }

  Widget _buildForm(BuildContext context, String restaurantId) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.glassCardDecoration(radius: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _editing == null ? 'Create coupon' : 'Edit coupon',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              Switch(
                value: _active,
                onChanged: (value) => setState(() => _active = value),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(labelText: 'Code'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'FIXED', label: Text('Fixed')),
              ButtonSegment(value: 'PERCENTAGE', label: Text('Percentage')),
            ],
            selected: {_discountType},
            onSelectionChanged: (value) =>
                setState(() => _discountType = value.first),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _discountValueController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Discount value'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _maxDiscountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Max discount amount'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _minOrderController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Min order amount'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _validFromController,
            decoration: const InputDecoration(
              labelText: 'Valid from',
              hintText: '2026-06-25T00:00:00Z',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _validToController,
            decoration: const InputDecoration(
              labelText: 'Valid to',
              hintText: '2026-07-25T00:00:00Z',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _usageLimitController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Usage limit'),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _saving ? null : () => _save(restaurantId),
                  icon: const Icon(Icons.save_outlined),
                  label: Text(_saving ? 'Saving...' : 'Save coupon'),
                ),
              ),
              if (_editing != null) ...[
                const SizedBox(width: 10),
                IconButton.outlined(
                  tooltip: 'Cancel edit',
                  onPressed: _clearForm,
                  icon: const Icon(Icons.close),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCouponTile(BuildContext context, CouponModel coupon) {
    final validFrom = formatCouponDateTime(coupon.validFrom);
    final validTo = formatCouponDateTime(coupon.validTo);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coupon.code,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  '${coupon.discountType} ${coupon.discountValue.toStringAsFixed(2)}',
                ),
                if (validFrom.isNotEmpty || validTo.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (validFrom.isNotEmpty) 'From $validFrom',
                      if (validTo.isNotEmpty) 'Till $validTo',
                    ].join('  |  '),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.darkCarbon.withValues(alpha: 0.72),
                    ),
                  ),
                ],
                Text(coupon.active ? 'Active' : 'Inactive'),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit coupon',
            onPressed: () => _edit(coupon),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete coupon',
            onPressed: () => _delete(coupon),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }

  Future<void> _save(String restaurantId) async {
    if (_codeController.text.trim().isEmpty ||
        _discountValueController.text.trim().isEmpty ||
        _validFromController.text.trim().isEmpty ||
        _validToController.text.trim().isEmpty) {
      showErrorSnackBar(context, 'Code, discount, and validity are required.');
      return;
    }
    setState(() => _saving = true);
    try {
      await context.read<OwnerCouponsCubit>().save(
        CouponModel(
          id: _editing?.id ?? '',
          code: _codeController.text.trim().toUpperCase(),
          description: _descriptionController.text.trim(),
          discountType: _discountType,
          discountValue:
              double.tryParse(_discountValueController.text.trim()) ?? 0,
          maxDiscountAmount: _maxDiscountController.text.trim().isEmpty
              ? null
              : double.tryParse(_maxDiscountController.text.trim()),
          minOrderAmount: double.tryParse(_minOrderController.text.trim()) ?? 0,
          restaurantId: restaurantId,
          restaurantName: '',
          active: _active,
          validFrom: _validFromController.text.trim(),
          validTo: _validToController.text.trim(),
          usageLimit: int.tryParse(_usageLimitController.text.trim()) ?? 0,
        ),
      );
      _clearForm();
      if (mounted) {
        showSuccessSnackBar(context, 'Coupon saved.');
      }
    } catch (error) {
      if (mounted) {
        showErrorSnackBar(context, error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _edit(CouponModel coupon) {
    setState(() {
      _editing = coupon;
      _codeController.text = coupon.code;
      _descriptionController.text = coupon.description;
      _discountType = coupon.discountType;
      _discountValueController.text = coupon.discountValue.toStringAsFixed(2);
      _maxDiscountController.text =
          coupon.maxDiscountAmount?.toStringAsFixed(2) ?? '';
      _minOrderController.text = coupon.minOrderAmount.toStringAsFixed(2);
      _validFromController.text = coupon.validFrom;
      _validToController.text = coupon.validTo;
      _usageLimitController.text = coupon.usageLimit.toString();
      _active = coupon.active;
    });
  }

  Future<void> _delete(CouponModel coupon) async {
    try {
      await context.read<OwnerCouponsCubit>().delete(coupon);
      if (mounted) {
        showSuccessSnackBar(context, 'Coupon deleted.');
      }
    } catch (error) {
      if (mounted) {
        showErrorSnackBar(context, error.toString());
      }
    }
  }

  void _clearForm() {
    setState(() {
      _editing = null;
      _codeController.clear();
      _descriptionController.clear();
      _discountType = 'FIXED';
      _discountValueController.clear();
      _maxDiscountController.clear();
      _minOrderController.clear();
      _validFromController.clear();
      _validToController.clear();
      _usageLimitController.clear();
      _active = true;
    });
  }
}
