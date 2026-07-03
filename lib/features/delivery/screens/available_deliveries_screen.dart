part of '../screens.dart';

class AvailableDeliveriesScreen extends StatelessWidget {
  const AvailableDeliveriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveryOrdersCubit, DeliveryOrdersState>(
      builder: (context, state) {
        if (state.status == DeliveryViewStatus.loading &&
            state.availableOrders.isEmpty) {
          return const AppLoader(label: 'Loading available orders...');
        }
        if (state.status == DeliveryViewStatus.failure) {
          return ErrorView(
            message: state.errorMessage ?? 'Failed to load delivery orders.',
            onRetry: () => context.read<DeliveryOrdersCubit>().load(),
          );
        }
        if (state.availableOrders.isEmpty) {
          return EmptyView(
            title: 'No ready pickups',
            message:
                'Paid orders show here after the restaurant marks them ready.',
            action: OutlinedButton.icon(
              onPressed: () => context.read<DeliveryOrdersCubit>().load(),
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.availableOrders.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final order = state.availableOrders[index];
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DeliveryOrderDetailScreen(order: order),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        order.orderNumber,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text('${order.restaurantName} -> ${order.customerName}'),
                      const SizedBox(height: 6),
                      Text(
                        'Charge ₹${order.deliveryCharge.toStringAsFixed(2)} • '
                        'Tip ₹${order.deliveryTipAmount.toStringAsFixed(2)} • '
                        'Payout ₹${order.deliveryPartnerPayoutAmount.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.moss,
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: () => _claim(context, order.id),
                        icon: const Icon(Icons.assignment_turned_in_outlined),
                        label: const Text('Claim delivery'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _claim(BuildContext context, String orderId) async {
    try {
      await context.read<DeliveryOrdersCubit>().claim(orderId);
      if (context.mounted) {
        showSuccessSnackBar(context, 'Delivery claimed.');
      }
    } catch (error) {
      if (context.mounted) {
        showErrorSnackBar(context, error.toString());
      }
    }
  }
}
