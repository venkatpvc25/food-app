part of '../screens.dart';

class MyRestaurantsScreen extends StatelessWidget {
  const MyRestaurantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OwnerRestaurantsCubit, OwnerRestaurantsState>(
      builder: (context, state) {
        if (state.status == OwnerViewStatus.loading &&
            state.restaurants.isEmpty) {
          return const AppLoader(label: 'Loading restaurants...');
        }
        if (state.status == OwnerViewStatus.failure) {
          return ErrorView(
            message: state.errorMessage ?? 'Failed to load restaurants.',
            onRetry: () => context.read<OwnerRestaurantsCubit>().load(),
          );
        }
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await AppRouter.push(
                      context,
                      BlocProvider.value(
                        value: context.read<OwnerRestaurantsCubit>(),
                        child: const RestaurantFormScreen(),
                      ),
                    );
                    if (context.mounted) {
                      await context.read<OwnerRestaurantsCubit>().load();
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Create restaurant'),
                ),
              ),
            ),
            Expanded(
              child: state.restaurants.isEmpty
                  ? const EmptyView(
                      title: 'No restaurants yet',
                      message: 'Create your first restaurant to begin.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: state.restaurants.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final restaurant = state.restaurants[index];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            title: Text(restaurant.name),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(restaurant.address),
                                  const SizedBox(height: 8),
                                  if (restaurant
                                      .razorpayLinkedAccountId
                                      .isNotEmpty)
                                    const Chip(
                                      avatar: Icon(Icons.check_circle_outline),
                                      label: Text('Payout setup complete'),
                                    )
                                  else
                                    const Text(
                                      'Payout setup pending. Contact admin to enable online payments.',
                                      style: TextStyle(color: Colors.orange),
                                    ),
                                ],
                              ),
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  await AppRouter.push(
                                    context,
                                    BlocProvider.value(
                                      value: context
                                          .read<OwnerRestaurantsCubit>(),
                                      child: RestaurantFormScreen(
                                        existing: restaurant,
                                      ),
                                    ),
                                  );
                                  if (context.mounted) {
                                    await context
                                        .read<OwnerRestaurantsCubit>()
                                        .load();
                                  }
                                } else if (value == 'categories') {
                                  await AppRouter.push(
                                    context,
                                    CategoryListScreen(restaurant: restaurant),
                                  );
                                } else if (value == 'menu') {
                                  await AppRouter.push(
                                    context,
                                    MenuItemListScreen(restaurant: restaurant),
                                  );
                                } else if (value == 'delete') {
                                  try {
                                    await context
                                        .read<OwnerRestaurantsCubit>()
                                        .delete(restaurant.id);
                                    if (context.mounted) {
                                      showSuccessSnackBar(
                                        context,
                                        'Restaurant deleted.',
                                      );
                                    }
                                  } catch (error) {
                                    if (context.mounted) {
                                      showErrorSnackBar(
                                        context,
                                        error.toString(),
                                      );
                                    }
                                  }
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'categories',
                                  child: Text('Categories'),
                                ),
                                PopupMenuItem(
                                  value: 'menu',
                                  child: Text('Menu items'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
