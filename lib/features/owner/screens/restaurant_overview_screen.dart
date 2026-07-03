part of '../screens.dart';

class _RestaurantOverviewScreen extends StatelessWidget {
  const _RestaurantOverviewScreen();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BlocBuilder<OwnerRestaurantsCubit, OwnerRestaurantsState>(
            builder: (context, state) {
              final missingOnboarding = state.restaurants
                  .where(
                    (restaurant) => restaurant.razorpayLinkedAccountId.isEmpty,
                  )
                  .toList();
              return _OwnerStatCard(
                title: 'Managed restaurants',
                value: '${state.restaurants.length}',
                subtitle: missingOnboarding.isEmpty
                    ? 'Use this area to add, edit, or remove restaurant profiles.'
                    : 'Payout setup pending. Contact admin to enable online payments.',
              );
            },
          ),
          const SizedBox(height: 16),
          BlocBuilder<OwnerOrdersCubit, OwnerOrdersState>(
            builder: (context, state) {
              final preparing = state.orders
                  .where((order) => order.status == 'PREPARING')
                  .length;
              return _OwnerStatCard(
                title: 'Orders in kitchen',
                value: '$preparing',
                subtitle:
                    'Restaurant order statuses can be updated from the orders tab.',
              );
            },
          ),
        ],
      ),
    );
  }
}
