part of '../screens.dart';

class DeliveryOrderDetailScreen extends StatelessWidget {
  const DeliveryOrderDetailScreen({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(order.orderNumber)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            order.restaurantName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text('Customer: ${order.customerName}'),
          Text('Status: ${order.status}'),
          Text(
            'Delivery partner: ${order.deliveryPartnerName.isEmpty ? 'Unassigned' : order.deliveryPartnerName}',
          ),
          const SizedBox(height: 16),
          _EarningsPanel(order: order),
          const SizedBox(height: 16),
          ...order.items.map(
            (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.name),
              subtitle: Text(
                '${item.quantity} x ₹${item.price.toStringAsFixed(2)}',
              ),
              trailing: Text('₹${item.lineTotal.toStringAsFixed(2)}'),
            ),
          ),
        ],
      ),
    );
  }
}

class _EarningsPanel extends StatelessWidget {
  const _EarningsPanel({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Earnings',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppTheme.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          _earningRow(
            context,
            'Delivery charge',
            '₹${order.deliveryCharge.toStringAsFixed(2)}',
          ),
          _earningRow(
            context,
            'Checkout tip',
            '₹${order.deliveryTipAmount.toStringAsFixed(2)}',
          ),
          _earningRow(
            context,
            'Total payout',
            '₹${order.deliveryPartnerPayoutAmount.toStringAsFixed(2)}',
            strong: true,
          ),
          _earningRow(
            context,
            'Payout status',
            _deliveryPayoutLabel(order.deliveryPayoutStatus),
          ),
          if (order.deliveryPayoutFailureReason.isNotEmpty)
            _earningRow(
              context,
              'Failure reason',
              order.deliveryPayoutFailureReason,
            ),
          if (order.deliveryPartnerRazorpayTransferId.isNotEmpty)
            _earningRow(
              context,
              'Transfer',
              order.deliveryPartnerRazorpayTransferId,
            ),
        ],
      ),
    );
  }

  Widget _earningRow(
    BuildContext context,
    String label,
    String value, {
    bool strong = false,
  }) {
    final style = strong
        ? Theme.of(context).textTheme.titleSmall
        : Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: style?.copyWith(
                color: AppTheme.ink,
                fontWeight: strong ? FontWeight.w900 : FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
