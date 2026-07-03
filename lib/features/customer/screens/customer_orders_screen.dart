part of '../screens.dart';

class CustomerOrdersScreen extends StatelessWidget {
  const CustomerOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        if (state.status == ViewStatus.loading && state.orders.isEmpty) {
          return const AppLoader(label: 'Loading orders...');
        }
        if (state.status == ViewStatus.failure) {
          return ErrorView(
            message: state.errorMessage ?? 'Failed to load orders.',
            onRetry: () => context.read<OrdersCubit>().load(),
          );
        }
        if (state.orders.isEmpty) {
          return const EmptyView(
            title: 'No orders yet',
            message: 'Your order history will show up here.',
          );
        }
        return RefreshIndicator(
          onRefresh: () => context.read<OrdersCubit>().load(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final order = state.orders[index];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(order.orderNumber),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text('${order.restaurantName} • ${order.status}'),
                  ),
                  trailing: Text('₹${order.total.toStringAsFixed(2)}'),
                  onTap: () => AppRouter.push(
                    context,
                    BlocProvider.value(
                      value: context.read<OrdersCubit>(),
                      child: OrderDetailScreen(orderId: order.id),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
