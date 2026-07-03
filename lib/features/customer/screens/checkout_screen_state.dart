part of '../screens.dart';

class _CheckoutScreenState extends State<CheckoutScreen> {
  late final bool _usesAccountCheckout;
  bool _openingPayment = false;
  bool _finalizingCheckout = false;
  bool _requestingGuestOtp = false;
  bool _initialCouponApplied = false;
  bool _couponsExpanded = false;
  static const _paymentMethod = 'ONLINE';
  static const _estimatedDeliveryCharge = 40.0;
  static const _estimatedTaxRate = 0.05;
  static const _quickTipAmounts = [0.0, 10.0, 20.0, 50.0];
  String? _selectedAddressId;
  double _deliveryTipAmount = 0;
  bool _customTipSelected = false;
  final _phoneController = TextEditingController();
  final _titleController = TextEditingController(text: 'Home');
  final _line1Controller = TextEditingController();
  final _line2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController(text: 'KA');
  final _notesController = TextEditingController();
  final _couponController = TextEditingController();
  final _tipController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _usesAccountCheckout =
        context.read<AuthCubit>().state.status == AuthStatus.authenticated;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _titleController.dispose();
    _line1Controller.dispose();
    _line2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _notesController.dispose();
    _couponController.dispose();
    _tipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repository = context.read<CustomerRepository>();
    CustomerCouponsCubit? customerCouponsCubit;
    try {
      customerCouponsCubit = context.read<CustomerCouponsCubit>();
    } catch (_) {
      customerCouponsCubit = null;
    }
    final providers = <BlocProvider>[
      if (widget.cartCubit != null)
        BlocProvider<CartCubit>.value(value: widget.cartCubit!)
      else
        BlocProvider<CartCubit>(
          create: (_) => CartCubit(repository: repository)..load(),
        ),
      if (customerCouponsCubit != null)
        BlocProvider<CustomerCouponsCubit>.value(value: customerCouponsCubit)
      else
        BlocProvider<CustomerCouponsCubit>(
          create: (_) => CustomerCouponsCubit(repository: repository)..load(),
        ),
      if (_usesAccountCheckout && widget.addressCubit != null)
        BlocProvider<AddressCubit>.value(value: widget.addressCubit!)
      else if (_usesAccountCheckout)
        BlocProvider<AddressCubit>(
          create: (_) => AddressCubit(repository: repository)..load(),
        ),
      if (_usesAccountCheckout && widget.ordersCubit != null)
        BlocProvider<OrdersCubit>.value(value: widget.ordersCubit!)
      else if (_usesAccountCheckout)
        BlocProvider<OrdersCubit>(
          create: (_) => OrdersCubit(repository: repository)..load(),
        ),
      BlocProvider<CheckoutCubit>(
        create: (_) => CheckoutCubit(repository: repository),
      ),
    ];
    return MultiBlocProvider(
      providers: providers,
      child: Builder(builder: _buildCheckout),
    );
  }

  Widget _buildCheckout(BuildContext context) {
    final addressState = _usesAccountCheckout
        ? context.watch<AddressCubit>().state
        : const AddressState();
    final cartState = context.watch<CartCubit>().state;
    final couponState = context.watch<CustomerCouponsCubit>().state;
    _applyInitialCouponIfNeeded(context, cartState.cart);
    if (_usesAccountCheckout) {
      _selectedAddressId ??=
          addressState.addresses
              .where((address) => address.defaultAddress)
              .firstOrNull
              ?.id ??
          addressState.addresses.firstOrNull?.id;
    }
    return BlocConsumer<CheckoutCubit, CheckoutState>(
      listener: (context, state) async {
        if (state.status == ViewStatus.failure) {
          if (_finalizingCheckout && mounted) {
            setState(() => _finalizingCheckout = false);
          }
          showErrorSnackBar(
            context,
            state.errorMessage ?? 'Failed to place order.',
          );
          return;
        }
        if (state.status == ViewStatus.success) {
          if (state.awaitingPayment && state.order != null) {
            await _openPayment(context, state.order!);
            return;
          }
          if (!_finalizingCheckout && mounted) {
            setState(() => _finalizingCheckout = true);
          }
          final cartCubit = context.read<CartCubit>();
          final ordersCubit = _usesAccountCheckout
              ? context.read<OrdersCubit>()
              : null;
          final authCubit = _usesAccountCheckout
              ? null
              : context.read<AuthCubit>();
          final navigator = Navigator.of(context);
          await cartCubit.clear();
          if (_usesAccountCheckout) {
            await ordersCubit!.load();
          } else {
            await authCubit!.restoreSession();
          }
          if (!context.mounted) {
            return;
          }
          showSuccessSnackBar(context, state.successMessage ?? 'Order placed.');
          if (state.order != null) {
            await navigator.pushReplacement(
              MaterialPageRoute(
                builder: (_) => OrderSuccessScreen(order: state.order!),
              ),
            );
          } else {
            navigator.pop();
          }
        }
      },
      builder: (context, state) {
        final paymentBusy =
            _openingPayment ||
            _finalizingCheckout ||
            (state.status == ViewStatus.loading && state.awaitingPayment);
        return Scaffold(
          appBar: AppBar(title: const Text('Checkout')),
          body: Stack(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _buildReceipt(context, cartState.cart, state.couponPreview),
                  const SizedBox(height: 14),
                  _buildCouponInput(
                    context,
                    cartState.cart,
                    state,
                    couponState.coupons,
                  ),
                  const SizedBox(height: 18),
                  _buildSectionTitle(context, 'Delivery details'),
                  const SizedBox(height: 10),
                  if (_usesAccountCheckout) ...[
                    DropdownButtonFormField<String>(
                      initialValue: _selectedAddressId,
                      items: addressState.addresses
                          .map(
                            (address) => DropdownMenuItem(
                              value: address.id,
                              child: Text('${address.title} - ${address.city}'),
                            ),
                          )
                          .toList(),
                      decoration: const InputDecoration(
                        labelText: 'Delivery address',
                      ),
                      onChanged: (value) =>
                          setState(() => _selectedAddressId = value),
                    ),
                  ] else ...[
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Address title',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _line1Controller,
                      decoration: const InputDecoration(
                        labelText: 'Address line 1',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _line2Controller,
                      decoration: const InputDecoration(
                        labelText: 'Address line 2',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _cityController,
                      decoration: const InputDecoration(labelText: 'City'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _stateController,
                      decoration: const InputDecoration(labelText: 'State'),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (state.awaitingPayment && state.order != null) ...[
                    _buildPaymentPending(context, state.order!),
                    const SizedBox(height: 16),
                  ],
                  _buildTipSelector(context),
                  const SizedBox(height: 18),
                  _buildSectionTitle(context, 'Order note'),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed:
                        state.status == ViewStatus.loading ||
                            _requestingGuestOtp ||
                            paymentBusy
                        ? null
                        : () => _submitCheckout(
                            context: context,
                            isAuthenticated: _usesAccountCheckout,
                            cart: cartState.cart,
                            couponCode: state.couponCode,
                          ),
                    child: Text(
                      state.status == ViewStatus.loading || _requestingGuestOtp
                          ? 'Placing order...'
                          : 'Place order',
                    ),
                  ),
                ],
              ),
              if (paymentBusy) _buildPaymentLoader(),
            ],
          ),
        );
      },
    );
  }

  void _applyInitialCouponIfNeeded(BuildContext context, CartModel cart) {
    final code = widget.initialCouponCode.trim().toUpperCase();
    if (_initialCouponApplied || code.isEmpty || cart.isEmpty) {
      return;
    }
    _initialCouponApplied = true;
    _couponController.text = code;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<CheckoutCubit>().previewCoupon(
        code: code,
        restaurantId: cart.restaurantId,
        subtotal: cart.subtotal,
      );
    });
  }

  Widget _buildReceipt(
    BuildContext context,
    CartModel cart,
    CouponPreviewModel? coupon,
  ) {
    final restaurantName = cart.restaurantName.isEmpty
        ? 'Current cart'
        : cart.restaurantName;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderGray),
        boxShadow: const [
          BoxShadow(
            color: Color(0x146C3117),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppTheme.darkCarbon,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.receipt_long,
                  color: AppTheme.pureWhite,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurantName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Hotel receipt preview',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.moss,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${cart.items.length} items',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppTheme.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDashedDivider(),
          const SizedBox(height: 8),
          ...cart.items.map((item) => _buildReceiptItem(context, item)),
          const SizedBox(height: 8),
          _buildDashedDivider(),
          const SizedBox(height: 12),
          _buildTotalRow(
            context,
            label: 'Subtotal',
            value: '₹${cart.subtotal.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 8),
          if (coupon != null) ...[
            _buildTotalRow(
              context,
              label: 'Coupon ${coupon.code}',
              value: '-₹${coupon.discountAmount.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 8),
          ],
          _buildTotalRow(
            context,
            label: 'Delivery',
            value: '₹${_estimatedDeliveryCharge.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 8),
          _buildTotalRow(
            context,
            label: 'Tax',
            value: '₹${_estimatedTax(cart, coupon).toStringAsFixed(2)}',
          ),
          const SizedBox(height: 8),
          _buildTotalRow(
            context,
            label: 'Delivery tip',
            value: '₹${_deliveryTipAmount.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 8),
          _buildTotalRow(context, label: 'Payment', value: 'Online'),
          const SizedBox(height: 10),
          _buildTotalRow(
            context,
            label: 'Estimated total',
            value: '₹${_estimatedTotal(cart, coupon).toStringAsFixed(2)}',
            strong: true,
          ),
        ],
      ),
    );
  }

  Widget _buildCouponInput(
    BuildContext context,
    CartModel cart,
    CheckoutState state,
    List<CouponModel> coupons,
  ) {
    final hasCoupon = state.couponPreview != null;
    final checkoutCoupons = _checkoutCoupons(coupons, cart, state.couponCode);
    final visibleCoupons = _couponsExpanded
        ? checkoutCoupons
        : checkoutCoupons.take(1).toList();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionTitle(context, 'Coupon'),
          const SizedBox(height: 10),
          if (checkoutCoupons.isNotEmpty) ...[
            ...visibleCoupons.map(
              (coupon) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildSelectableCoupon(context, cart, state, coupon),
              ),
            ),
            if (checkoutCoupons.length > 1) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () =>
                      setState(() => _couponsExpanded = !_couponsExpanded),
                  icon: Icon(
                    _couponsExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                  ),
                  label: Text(
                    _couponsExpanded
                        ? 'Show fewer coupons'
                        : 'Show all coupons',
                  ),
                ),
              ),
              const SizedBox(height: 2),
            ],
          ],
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Coupon code',
                    prefixIcon: Icon(Icons.confirmation_number_outlined),
                  ),
                  onChanged: (_) {
                    if (hasCoupon) {
                      context.read<CheckoutCubit>().clearCoupon();
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filled(
                tooltip: hasCoupon ? 'Remove coupon' : 'Apply coupon',
                onPressed: state.couponBusy
                    ? null
                    : () {
                        if (hasCoupon) {
                          _couponController.clear();
                          context.read<CheckoutCubit>().clearCoupon();
                          return;
                        }
                        context.read<CheckoutCubit>().previewCoupon(
                          code: _couponController.text,
                          restaurantId: cart.restaurantId,
                          subtotal: cart.subtotal,
                        );
                      },
                icon: state.couponBusy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(hasCoupon ? Icons.close : Icons.check),
              ),
            ],
          ),
          if (state.couponPreview != null) ...[
            const SizedBox(height: 8),
            Text(
              'Saved ₹${state.couponPreview!.discountAmount.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.moss,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<CouponModel> _checkoutCoupons(
    List<CouponModel> coupons,
    CartModel cart,
    String selectedCode,
  ) {
    final selected = selectedCode.trim().toUpperCase();
    final seenCodes = <String>{};
    final applicable = coupons.where((coupon) {
      final code = coupon.code.trim().toUpperCase();
      final restaurantMatches =
          coupon.restaurantId.isEmpty ||
          coupon.restaurantId == cart.restaurantId;
      return coupon.active &&
          code.isNotEmpty &&
          restaurantMatches &&
          seenCodes.add(code);
    }).toList();
    applicable.sort((a, b) {
      final aSelected = a.code.trim().toUpperCase() == selected;
      final bSelected = b.code.trim().toUpperCase() == selected;
      if (aSelected != bSelected) {
        return aSelected ? -1 : 1;
      }
      final aRestaurant = a.restaurantId.isNotEmpty;
      final bRestaurant = b.restaurantId.isNotEmpty;
      if (aRestaurant != bRestaurant) {
        return aRestaurant ? -1 : 1;
      }
      return a.minOrderAmount.compareTo(b.minOrderAmount);
    });
    return applicable;
  }

  Widget _buildSelectableCoupon(
    BuildContext context,
    CartModel cart,
    CheckoutState state,
    CouponModel coupon,
  ) {
    final code = coupon.code.trim().toUpperCase();
    final selected = state.couponCode.trim().toUpperCase() == code;
    final discount = coupon.discountType == 'PERCENTAGE'
        ? '${coupon.discountValue.toStringAsFixed(0)}% off'
        : 'Flat ₹${coupon.discountValue.toStringAsFixed(0)} off';
    final description = coupon.description.trim().isEmpty
        ? 'Valid at checkout'
        : coupon.description.trim();
    final canUse = !state.couponBusy && !cart.isEmpty;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: canUse
            ? () {
                if (selected) {
                  _couponController.clear();
                  context.read<CheckoutCubit>().clearCoupon();
                  return;
                }
                _couponController.text = code;
                context.read<CheckoutCubit>().previewCoupon(
                  code: code,
                  restaurantId: cart.restaurantId,
                  subtotal: cart.subtotal,
                );
              }
            : null,
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.saffronGold.withValues(alpha: 0.14)
                : AppTheme.cream.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? AppTheme.saffronGold : AppTheme.borderGray,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: selected ? AppTheme.darkCarbon : AppTheme.pureWhite,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.borderGray),
                ),
                child: Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.local_offer_outlined,
                  color: selected ? AppTheme.saffronGold : AppTheme.emberRed,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            code,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          discount,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: AppTheme.emberRed,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.darkCarbon.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (state.couponBusy && selected)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  selected ? Icons.close_rounded : Icons.add_circle_outline,
                  color: selected ? AppTheme.emberRed : AppTheme.moss,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTipSelector(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionTitle(context, 'Delivery tip'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickTipAmounts.map((amount) {
              final selected =
                  !_customTipSelected && _deliveryTipAmount == amount;
              return ChoiceChip(
                label: Text('₹${amount.toStringAsFixed(0)}'),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    _customTipSelected = false;
                    _deliveryTipAmount = amount;
                    _tipController.clear();
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _tipController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            decoration: const InputDecoration(
              labelText: 'Custom tip',
              prefixIcon: Icon(Icons.currency_rupee),
            ),
            onTap: () {
              if (!_customTipSelected) {
                setState(() => _customTipSelected = true);
              }
            },
            onChanged: (value) {
              setState(() {
                _customTipSelected = true;
                _deliveryTipAmount = double.tryParse(value) ?? 0;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptItem(BuildContext context, CartItemModel item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 34,
            child: Text(
              '${item.quantity}x',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppTheme.ink,
              ),
            ),
          ),
          Expanded(
            child: Text(
              item.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '₹${item.lineTotal.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppTheme.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(
    BuildContext context, {
    required String label,
    required String value,
    bool strong = false,
  }) {
    final style = strong
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: style?.copyWith(
              color: AppTheme.darkCarbon,
              fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: style?.copyWith(
            color: AppTheme.ink,
            fontWeight: strong ? FontWeight.w900 : FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildDashedDivider() {
    return Row(
      children: List.generate(
        18,
        (index) => Expanded(
          child: Container(
            height: 1,
            margin: EdgeInsets.only(right: index == 17 ? 0 : 5),
            color: AppTheme.borderGray,
          ),
        ),
      ),
    );
  }

  double _discountedSubtotal(CartModel cart, CouponPreviewModel? coupon) {
    final discount = coupon?.discountAmount ?? 0;
    final subtotal = cart.subtotal - discount;
    return subtotal < 0 ? 0 : subtotal;
  }

  double _estimatedTax(CartModel cart, CouponPreviewModel? coupon) {
    return _discountedSubtotal(cart, coupon) * _estimatedTaxRate;
  }

  double _estimatedTotal(CartModel cart, CouponPreviewModel? coupon) {
    return _discountedSubtotal(cart, coupon) +
        _estimatedDeliveryCharge +
        _estimatedTax(cart, coupon) +
        _deliveryTipAmount;
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: AppTheme.ink,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  Widget _buildPaymentPending(BuildContext context, OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.saffronGold.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.saffronGold.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(Icons.payments_outlined, color: AppTheme.emberRed),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Complete Razorpay payment to confirm your order.'),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Retry payment',
            onPressed: _openingPayment
                ? null
                : () => _retryPayment(context, order),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentLoader() {
    return Positioned.fill(
      child: ColoredBox(
        color: AppTheme.darkCarbon.withValues(alpha: 0.38),
        child: const AppLoader(label: 'Confirming Razorpay payment...'),
      ),
    );
  }

  Future<void> _openPayment(BuildContext context, OrderModel order) async {
    final checkout = order.razorpayCheckout;
    if (_openingPayment || checkout == null || !checkout.isReady) {
      return;
    }
    setState(() => _openingPayment = true);
    try {
      final response = await openRazorpayCheckout(
        checkout: checkout,
        name: 'Foodie',
        description: 'Order Payment',
      );
      if (!context.mounted) {
        return;
      }
      await context.read<CheckoutCubit>().verifyRazorpayPayment(
        orderId: order.id,
        razorpayOrderId: response.razorpayOrderId,
        razorpayPaymentId: response.razorpayPaymentId,
        razorpaySignature: response.razorpaySignature,
      );
    } catch (error) {
      if (mounted) {
        setState(() => _finalizingCheckout = false);
      }
      if (context.mounted) {
        showErrorSnackBar(context, 'Payment pending: ${error.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _openingPayment = false);
      }
    }
  }

  Future<void> _retryPayment(BuildContext context, OrderModel order) async {
    try {
      final checkout = await context
          .read<CustomerRepository>()
          .createRazorpayPaymentOrder(order.id);
      if (!context.mounted) {
        return;
      }
      await _openPayment(context, order.copyWithRazorpay(checkout));
    } catch (error) {
      if (context.mounted) {
        showErrorSnackBar(context, error.toString());
      }
    }
  }

  Future<void> _submitCheckout({
    required BuildContext context,
    required bool isAuthenticated,
    required CartModel cart,
    required String couponCode,
  }) async {
    if (cart.items.isEmpty) {
      showErrorSnackBar(context, 'Your cart is empty');
      return;
    }
    if (isAuthenticated) {
      if (_selectedAddressId == null || _selectedAddressId!.isEmpty) {
        showErrorSnackBar(context, 'Please choose a delivery address');
        return;
      }
      await context.read<CheckoutCubit>().placeOrder(
        addressId: _selectedAddressId!,
        paymentMethod: _paymentMethod,
        notes: _notesController.text.trim(),
        couponCode: couponCode,
        deliveryTipAmount: _deliveryTipAmount,
      );
      return;
    }
    if (_phoneController.text.trim().isEmpty ||
        _line1Controller.text.trim().isEmpty ||
        _cityController.text.trim().isEmpty ||
        _stateController.text.trim().isEmpty) {
      showErrorSnackBar(context, 'Please fill phone and address details');
      return;
    }
    final phone = _phoneController.text.trim();
    setState(() => _requestingGuestOtp = true);
    try {
      final otp = await context
          .read<CustomerRepository>()
          .requestGuestCheckoutOtp(phone: phone);
      if (!context.mounted) {
        return;
      }
      final verificationCode = await _openGuestOtpScreen(context, otp);
      if (!context.mounted || verificationCode == null) {
        return;
      }
      await context.read<CheckoutCubit>().placeGuestOrder(
        phone: phone,
        verificationCode: verificationCode,
        address: AddressModel(
          id: '',
          title: _titleController.text.trim().isEmpty
              ? 'Home'
              : _titleController.text.trim(),
          addressLine1: _line1Controller.text.trim(),
          addressLine2: _line2Controller.text.trim(),
          city: _cityController.text.trim(),
          state: _stateController.text.trim(),
          latitude: 0,
          longitude: 0,
          defaultAddress: true,
        ),
        cart: cart,
        paymentMethod: _paymentMethod,
        notes: _notesController.text.trim(),
        couponCode: couponCode,
        deliveryTipAmount: _deliveryTipAmount,
      );
    } catch (error) {
      if (context.mounted) {
        showErrorSnackBar(context, error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _requestingGuestOtp = false);
      }
    }
  }

  Future<String?> _openGuestOtpScreen(
    BuildContext context,
    GuestCheckoutOtpResponse otp,
  ) {
    return AppRouter.push<String>(context, GuestCheckoutOtpScreen(otp: otp));
  }
}
