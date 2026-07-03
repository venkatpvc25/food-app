part of '../screens.dart';

class RestaurantOrderDetailScreen extends StatelessWidget {
  const RestaurantOrderDetailScreen({super.key, required this.order});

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
          Text('Payment: ${order.paymentMethod} • ${order.paymentStatus}'),
          Text(
            'Restaurant payout: ₹${order.restaurantPayoutAmount.toStringAsFixed(2)}',
          ),
          Text(
            'Platform commission: ₹${order.platformCommissionAmount.toStringAsFixed(2)}',
          ),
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
