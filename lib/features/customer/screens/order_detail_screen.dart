part of '../screens.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  static const _showCancelAction = false;

  late Future<OrderModel> _orderFuture;
  final _restaurantCommentController = TextEditingController();
  final _deliveryCommentController = TextEditingController();
  final Map<String, TextEditingController> _menuCommentControllers = {};
  int _restaurantRating = 5;
  int _deliveryRating = 5;
  final Map<String, int> _menuRatings = {};
  bool _submittingFeedback = false;
  bool _retryingPayment = false;

  @override
  void initState() {
    super.initState();
    _orderFuture = context.read<CustomerRepository>().orderDetail(
      widget.orderId,
    );
  }

  @override
  void dispose() {
    _restaurantCommentController.dispose();
    _deliveryCommentController.dispose();
    for (final controller in _menuCommentControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Order',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Stack(
        children: [
          FutureBuilder<OrderModel>(
            future: _orderFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const AppLoader(label: 'Loading order...');
              }
              if (snapshot.hasError) {
                return ErrorView(message: snapshot.error.toString());
              }
              final order = snapshot.data;
              if (order == null) {
                return const EmptyView(
                  title: 'Order not found',
                  message: 'The selected order could not be loaded.',
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _buildReceipt(context, order),
                  if (_shouldShowRefundNotice(order)) ...[
                    const SizedBox(height: 16),
                    _buildRefundNotice(context, order),
                  ],
                  const SizedBox(height: 16),
                  _buildTrackingTimeline(context, order),
                  if (order.status == 'DELIVERED') ...[
                    const SizedBox(height: 20),
                    _buildDeliveredFeedback(context, order),
                  ],
                  if (_canRetryPayment(order)) ...[
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _retryingPayment
                          ? null
                          : () => _retryPayment(context, order),
                      icon: const Icon(Icons.payment),
                      label: const Text('Retry payment'),
                    ),
                  ],
                  if (_showCancelAction && order.status == 'PLACED') ...[
                    const SizedBox(height: 20),
                    OutlinedButton(
                      onPressed: () async {
                        final repository = context.read<CustomerRepository>();
                        final ordersCubit = context.read<OrdersCubit>();
                        final navigator = Navigator.of(context);
                        try {
                          await repository.cancelOrder(widget.orderId);
                          if (context.mounted) {
                            await ordersCubit.load();
                          }
                          if (context.mounted) {
                            showSuccessSnackBar(context, 'Order cancelled.');
                            navigator.pop();
                          }
                        } catch (error) {
                          if (context.mounted) {
                            showErrorSnackBar(context, error.toString());
                          }
                        }
                      },
                      child: const Text('Cancel order'),
                    ),
                  ],
                ],
              );
            },
          ),
          if (_retryingPayment) _buildPaymentLoader(),
        ],
      ),
    );
  }

  Future<void> _retryPayment(BuildContext context, OrderModel order) async {
    setState(() => _retryingPayment = true);
    try {
      final repository = context.read<CustomerRepository>();
      final checkout = await repository.createRazorpayPaymentOrder(order.id);
      final response = await openRazorpayCheckout(
        checkout: checkout,
        name: 'Foodie',
        description: 'Order Payment',
      );
      await repository.verifyRazorpayPayment(
        orderId: order.id,
        razorpayOrderId: response.razorpayOrderId,
        razorpayPaymentId: response.razorpayPaymentId,
        razorpaySignature: response.razorpaySignature,
      );
      if (!context.mounted) {
        return;
      }
      await context.read<OrdersCubit>().load();
      if (!context.mounted) {
        return;
      }
      showSuccessSnackBar(context, 'Payment verified.');
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: order.id)),
      );
    } catch (error) {
      if (context.mounted) {
        showErrorSnackBar(context, error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _retryingPayment = false);
      }
    }
  }

  bool _canRetryPayment(OrderModel order) {
    if (order.paymentMethod != 'ONLINE') {
      return false;
    }
    final status = order.paymentStatus.toUpperCase();
    return status == 'FAILED' ||
        status == 'PAYMENT_FAILED' ||
        status == 'FAILURE';
  }

  Widget _buildReceipt(BuildContext context, OrderModel order) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.94),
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
                      order.restaurantName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.orderNumber,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.moss,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildStatusChip(context, _displayOrderStatus(order)),
            ],
          ),
          const SizedBox(height: 16),
          _buildDashedDivider(),
          const SizedBox(height: 10),
          _buildReceiptMetaRow(context, 'Payment', order.paymentStatus),
          _buildReceiptMetaRow(context, 'Method', order.paymentMethod),
          _buildReceiptMetaRow(
            context,
            'Notes',
            order.notes.isEmpty ? 'None' : order.notes,
          ),
          const SizedBox(height: 10),
          _buildDashedDivider(),
          const SizedBox(height: 8),
          ...order.items.map((item) => _buildReceiptItem(context, item)),
          const SizedBox(height: 8),
          _buildDashedDivider(),
          const SizedBox(height: 12),
          _buildTotalRow(
            context,
            label: 'Subtotal',
            value: '₹${order.subtotal.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 8),
          _buildTotalRow(
            context,
            label: 'Delivery',
            value: '₹${order.deliveryCharge.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 8),
          _buildTotalRow(
            context,
            label: 'Tax',
            value: '₹${order.tax.toStringAsFixed(2)}',
          ),
          if (order.discountAmount > 0) ...[
            const SizedBox(height: 8),
            _buildTotalRow(
              context,
              label: order.couponCode.isEmpty
                  ? 'Coupon discount'
                  : 'Coupon ${order.couponCode}',
              value: '-₹${order.discountAmount.toStringAsFixed(2)}',
            ),
          ],
          if (order.deliveryTipAmount > 0) ...[
            const SizedBox(height: 8),
            _buildTotalRow(
              context,
              label: 'Delivery tip',
              value: '₹${order.deliveryTipAmount.toStringAsFixed(2)}',
            ),
          ],
          const SizedBox(height: 10),
          _buildTotalRow(
            context,
            label: 'Total',
            value: '₹${order.total.toStringAsFixed(2)}',
            strong: true,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, String status) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 180),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.cream.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Text(
        status,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppTheme.ink,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  bool _shouldShowRefundNotice(OrderModel order) {
    return order.refundStatus == 'REFUND_REQUIRED' ||
        (order.status == 'CANCELLED' && order.paymentStatus == 'PAID');
  }

  Widget _buildRefundNotice(BuildContext context, OrderModel order) {
    final title = order.status == 'CANCELLED'
        ? 'Cancelled - refund review pending'
        : 'Refund review pending';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.saffronGold.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.saffronGold.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.receipt_long_outlined, color: AppTheme.emberRed),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppTheme.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                if (order.refundReason.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(order.refundReason),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _displayOrderStatus(OrderModel order) {
    if (order.status == 'CANCELLED') {
      if (order.paymentStatus == 'PAID' ||
          order.refundStatus == 'REFUND_REQUIRED') {
        return 'Cancelled - refund review pending';
      }
      return 'Cancelled';
    }
    if (order.refundStatus == 'REFUND_REQUIRED') {
      return 'Refund review pending';
    }
    return order.status;
  }

  Widget _buildTrackingTimeline(BuildContext context, OrderModel order) {
    final steps = order.status == 'CANCELLED'
        ? const ['PLACED', 'CANCELLED']
        : const [
            'PLACED',
            'ACCEPTED',
            'PREPARING',
            'READY',
            'PICKED_UP',
            'OUT_FOR_DELIVERY',
            'DELIVERED',
          ];
    final currentIndex = steps.indexOf(order.status);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeading(context, 'Order tracking'),
          const SizedBox(height: 12),
          ...steps.asMap().entries.map((entry) {
            final index = entry.key;
            final step = entry.value;
            final done = currentIndex >= index && currentIndex >= 0;
            final active = currentIndex == index;
            return _TimelineStep(
              label: _statusLabel(step),
              done: done,
              active: active,
              last: index == steps.length - 1,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSectionHeading(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: AppTheme.ink,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'PLACED':
        return 'Order placed';
      case 'ACCEPTED':
        return 'Restaurant accepted';
      case 'PREPARING':
        return 'Preparing';
      case 'READY':
        return 'Ready for pickup';
      case 'PICKED_UP':
        return 'Picked up';
      case 'OUT_FOR_DELIVERY':
        return 'Out for delivery';
      case 'DELIVERED':
        return 'Delivered';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return status;
    }
  }

  Widget _buildPaymentLoader() {
    return Positioned.fill(
      child: ColoredBox(
        color: AppTheme.darkCarbon.withValues(alpha: 0.38),
        child: const AppLoader(label: 'Verifying Razorpay payment...'),
      ),
    );
  }

  Widget _buildReceiptMetaRow(
    BuildContext context,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.darkCarbon.withValues(alpha: 0.72),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptItem(BuildContext context, OrderItemModel item) {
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '₹${item.price.toStringAsFixed(2)} each',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.darkCarbon.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '₹${item.lineTotal.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w900,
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

  Widget _buildDeliveredFeedback(BuildContext context, OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Rate this order',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppTheme.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          _RatingEditor(
            title: 'Restaurant',
            rating: _restaurantRating,
            commentController: _restaurantCommentController,
            onRatingChanged: (value) =>
                setState(() => _restaurantRating = value),
          ),
          const SizedBox(height: 12),
          ...order.items.map((item) {
            final controller = _menuCommentControllers.putIfAbsent(
              item.menuItemId,
              TextEditingController.new,
            );
            final rating = _menuRatings[item.menuItemId] ?? 5;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _RatingEditor(
                title: item.name,
                rating: rating,
                commentController: controller,
                onRatingChanged: (value) =>
                    setState(() => _menuRatings[item.menuItemId] = value),
              ),
            );
          }),
          if (order.deliveryPartnerId.isNotEmpty) ...[
            _RatingEditor(
              title: 'Delivery partner',
              rating: _deliveryRating,
              commentController: _deliveryCommentController,
              onRatingChanged: (value) =>
                  setState(() => _deliveryRating = value),
            ),
          ],
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _submittingFeedback
                ? null
                : () => _submitRatings(context, order),
            icon: const Icon(Icons.star_rate_rounded),
            label: Text(
              _submittingFeedback ? 'Submitting ratings...' : 'Submit ratings',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitRatings(BuildContext context, OrderModel order) async {
    setState(() => _submittingFeedback = true);
    try {
      final repository = context.read<CustomerRepository>();
      await repository.rateRestaurant(
        orderId: order.id,
        rating: _restaurantRating,
        comment: _restaurantCommentController.text.trim(),
      );
      for (final item in order.items) {
        await repository.rateMenuItem(
          orderId: order.id,
          menuItemId: item.menuItemId,
          rating: _menuRatings[item.menuItemId] ?? 5,
          comment: _menuCommentControllers[item.menuItemId]?.text.trim() ?? '',
        );
      }
      if (order.deliveryPartnerId.isNotEmpty) {
        await repository.rateDeliveryPartner(
          orderId: order.id,
          rating: _deliveryRating,
          comment: _deliveryCommentController.text.trim(),
        );
      }
      if (context.mounted) {
        showSuccessSnackBar(context, 'Ratings submitted.');
      }
    } catch (error) {
      if (context.mounted) {
        showErrorSnackBar(context, error.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _submittingFeedback = false);
      }
    }
  }
}

class _RatingEditor extends StatelessWidget {
  const _RatingEditor({
    required this.title,
    required this.rating,
    required this.commentController,
    required this.onRatingChanged,
  });

  final String title;
  final int rating;
  final TextEditingController commentController;
  final ValueChanged<int> onRatingChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppTheme.darkCarbon,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(5, (index) {
            final value = index + 1;
            return IconButton(
              tooltip: '$value star',
              visualDensity: VisualDensity.compact,
              onPressed: () => onRatingChanged(value),
              icon: Icon(
                value <= rating ? Icons.star_rounded : Icons.star_border,
                color: AppTheme.saffronGold,
              ),
            );
          }),
        ),
        TextField(
          controller: commentController,
          minLines: 1,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Comment'),
        ),
      ],
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.label,
    required this.done,
    required this.active,
    required this.last,
  });

  final String label;
  final bool done;
  final bool active;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final color = done
        ? AppTheme.moss
        : AppTheme.darkCarbon.withValues(alpha: 0.32);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: done ? AppTheme.moss : AppTheme.cream,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color),
              ),
              child: Icon(
                done ? Icons.check : Icons.circle_outlined,
                size: 16,
                color: done ? AppTheme.pureWhite : color,
              ),
            ),
            if (!last)
              Container(
                width: 2,
                height: 24,
                color: color.withValues(alpha: done ? 0.65 : 0.22),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: active ? AppTheme.ink : AppTheme.darkCarbon,
                fontWeight: active || done ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
