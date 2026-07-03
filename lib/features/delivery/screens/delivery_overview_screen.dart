part of '../screens.dart';

class _DeliveryOverviewScreen extends StatelessWidget {
  const _DeliveryOverviewScreen({required this.onOpenAvailable});

  final VoidCallback onOpenAvailable;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveryOrdersCubit, DeliveryOrdersState>(
      builder: (context, state) {
        if (state.status == DeliveryViewStatus.loading &&
            state.availableOrders.isEmpty &&
            state.myOrders.isEmpty) {
          return const AppLoader(label: 'Loading delivery summary...');
        }
        final dashboard = state.dashboard;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _DeliveryStatCard(
              title: 'Ready pickup jobs',
              value: '${state.availableOrders.length}',
              subtitle:
                  'Paid orders appear here after the restaurant marks them ready.',
              actionLabel: 'View and claim',
              onTap: onOpenAvailable,
            ),
            const SizedBox(height: 16),
            _DeliveryStatCard(
              title: 'Active deliveries',
              value: '${dashboard.activeOrderCount}',
              subtitle: 'Orders currently assigned to you.',
            ),
            const SizedBox(height: 16),
            _DeliveryStatCard(
              title: 'Delivered orders',
              value: '${dashboard.deliveredOrderCount}',
              subtitle: 'Completed doorstep handoffs.',
            ),
            const SizedBox(height: 16),
            _DeliveryStatCard(
              title: 'Total earnings',
              value: '₹${dashboard.totalEarningsWithTips.toStringAsFixed(2)}',
              subtitle: 'Delivery fees plus checkout tips.',
            ),
            const SizedBox(height: 16),
            _DeliveryStatCard(
              title: 'Delivery fees',
              value: '₹${dashboard.totalEarnings.toStringAsFixed(2)}',
              subtitle: 'Delivery earnings from completed orders.',
            ),
            const SizedBox(height: 16),
            _DeliveryStatCard(
              title: 'Tips',
              value: '₹${dashboard.totalTips.toStringAsFixed(2)}',
              subtitle: 'Checkout tips released after OTP delivery.',
            ),
            if (dashboard.activeOrders.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Active now',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              ...dashboard.activeOrders
                  .take(3)
                  .map((order) => _DeliveryOrderSummaryTile(order: order)),
            ],
          ],
        );
      },
    );
  }
}
