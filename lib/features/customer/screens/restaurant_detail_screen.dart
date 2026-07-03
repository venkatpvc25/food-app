part of '../screens.dart';

class RestaurantDetailScreen extends StatelessWidget {
  const RestaurantDetailScreen({
    super.key,
    required this.restaurantId,
    required this.restaurant,
  });

  final String restaurantId;
  final RestaurantModel restaurant;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          RestaurantDetailCubit(repository: context.read<CustomerRepository>())
            ..load(restaurantId, restaurant: restaurant),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Restaurant details'),
          actions: const [_CustomerCartAction()],
        ),
        body: BlocBuilder<RestaurantDetailCubit, RestaurantDetailState>(
          builder: (context, state) {
            if (state.status == ViewStatus.loading &&
                state.restaurant == null) {
              return const AppLoader(label: 'Loading restaurant...');
            }
            if (state.status == ViewStatus.failure) {
              return ErrorView(
                message: state.errorMessage ?? 'Failed to load restaurant.',
                onRetry: () =>
                    context.read<RestaurantDetailCubit>().load(restaurantId),
              );
            }
            final currentRestaurant = state.restaurant;
            if (currentRestaurant == null) {
              return const EmptyView(
                title: 'No details',
                message: 'Restaurant details are not available.',
              );
            }
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  currentRestaurant.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  currentRestaurant.description.isEmpty
                      ? 'No description provided.'
                      : currentRestaurant.description,
                ),
                const SizedBox(height: 16),
                _InfoRow(label: 'Phone', value: currentRestaurant.phone),
                _InfoRow(label: 'Address', value: currentRestaurant.address),
                _InfoRow(
                  label: 'Coordinates',
                  value:
                      '${currentRestaurant.latitude}, ${currentRestaurant.longitude}',
                ),
                _InfoRow(
                  label: 'Open',
                  value: currentRestaurant.open ? 'Yes' : 'No',
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => AppRouter.push(
                    context,
                    MultiBlocProvider(
                      providers: [
                        BlocProvider.value(value: context.read<CartCubit>()),
                        BlocProvider.value(
                          value: context.read<CustomerCouponsCubit>(),
                        ),
                      ],
                      child: MenuScreen(
                        restaurantId: restaurantId,
                        restaurantName: currentRestaurant.name,
                        restaurantImageUrl: currentRestaurant.imageUrl,
                      ),
                    ),
                  ),
                  child: const Text('View menu'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
