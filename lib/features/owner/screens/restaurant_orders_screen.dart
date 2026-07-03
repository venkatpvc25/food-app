part of '../screens.dart';

class RestaurantOrdersScreen extends StatelessWidget {
  const RestaurantOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OwnerOrdersCubit, OwnerOrdersState>(
      builder: (context, state) {
        final restaurants = context
            .watch<OwnerRestaurantsCubit>()
            .state
            .restaurants;
        final hasPaymentGap = restaurants.any(
          (restaurant) => restaurant.razorpayLinkedAccountId.isEmpty,
        );
        if (state.status == OwnerViewStatus.loading && state.orders.isEmpty) {
          return const AppLoader(label: 'Loading restaurant orders...');
        }
        if (state.status == OwnerViewStatus.failure) {
          return ErrorView(
            message: state.errorMessage ?? 'Failed to load orders.',
            onRetry: () => context.read<OwnerOrdersCubit>().load(),
          );
        }
        if (state.orders.isEmpty) {
          return const EmptyView(
            title: 'No restaurant orders',
            message: 'Incoming orders will land here.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.orders.length + (hasPaymentGap ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (hasPaymentGap && index == 0) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Payout setup pending. Contact admin to enable online payments.',
                  ),
                ),
              );
            }
            final orderIndex = hasPaymentGap ? index - 1 : index;
            final order = state.orders[orderIndex];
            return Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => AppRouter.push(
                  context,
                  RestaurantOrderDetailScreen(order: order),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              order.orderNumber,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          _StatusBadge(status: order.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${order.customerName}\n'
                        'Payout ₹${order.restaurantPayoutAmount.toStringAsFixed(2)} • '
                        'Commission ₹${order.platformCommissionAmount.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 14),
                      _OrderActionButtons(
                        order: order,
                        onStatus: (status) =>
                            _updateStatus(context, order.id, status),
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

  Future<void> _updateStatus(
    BuildContext context,
    String orderId,
    String status,
  ) async {
    try {
      await context.read<OwnerOrdersCubit>().updateStatus(orderId, status);
      if (context.mounted) {
        showSuccessSnackBar(context, 'Order status updated.');
      }
    } catch (error) {
      if (context.mounted) {
        showErrorSnackBar(context, error.toString());
      }
    }
  }
}

class _OrderActionButtons extends StatelessWidget {
  const _OrderActionButtons({required this.order, required this.onStatus});

  final OrderModel order;
  final ValueChanged<String> onStatus;

  @override
  Widget build(BuildContext context) {
    final status = order.status.toUpperCase();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _statusButton(
          context,
          label: 'Accept',
          icon: Icons.check_circle_outline,
          status: 'ACCEPTED',
          enabled: status == 'PLACED',
        ),
        _statusButton(
          context,
          label: 'Preparing',
          icon: Icons.soup_kitchen_outlined,
          status: 'PREPARING',
          enabled: status == 'ACCEPTED',
        ),
        _statusButton(
          context,
          label: 'Ready',
          icon: Icons.room_service_outlined,
          status: 'READY',
          enabled: status == 'PREPARING',
        ),
        _statusButton(
          context,
          label: 'Cancel',
          icon: Icons.cancel_outlined,
          status: 'CANCELLED',
          enabled: ![
            'READY',
            'PICKED_UP',
            'OUT_FOR_DELIVERY',
            'DELIVERED',
            'CANCELLED',
          ].contains(status),
          destructive: true,
        ),
      ],
    );
  }

  Widget _statusButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required String status,
    required bool enabled,
    bool destructive = false,
  }) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [Icon(icon, size: 18), const SizedBox(width: 6), Text(label)],
    );
    if (destructive) {
      return OutlinedButton(
        onPressed: enabled ? () => onStatus(status) : null,
        child: child,
      );
    }
    return FilledButton.tonal(
      onPressed: enabled ? () => onStatus(status) : null,
      child: child,
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 118),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.cream.withValues(alpha: 0.8),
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
}
