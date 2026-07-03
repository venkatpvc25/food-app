part of '../screens.dart';

class _DeliveryOrderSummaryTile extends StatelessWidget {
  const _DeliveryOrderSummaryTile({required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(order.orderNumber),
        subtitle: Text(
          '${order.restaurantName} • ${order.status}\n'
          'Tip ₹${order.deliveryTipAmount.toStringAsFixed(2)} • '
          '${_deliveryPayoutLabel(order.deliveryPayoutStatus)}',
        ),
        trailing: Text(
          '₹${order.deliveryPartnerPayoutAmount.toStringAsFixed(2)}',
        ),
      ),
    );
  }
}
