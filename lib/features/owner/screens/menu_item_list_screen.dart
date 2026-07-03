part of '../screens.dart';

class MenuItemListScreen extends StatelessWidget {
  const MenuItemListScreen({super.key, required this.restaurant});

  final RestaurantModel restaurant;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          OwnerCatalogCubit(repository: context.read<OwnerRepository>())
            ..load(restaurant.id),
      child: Scaffold(
        appBar: AppBar(title: Text('${restaurant.name} menu')),
        body: BlocBuilder<OwnerCatalogCubit, OwnerCatalogState>(
          builder: (context, state) {
            if (state.status == OwnerViewStatus.loading &&
                state.menuItems.isEmpty) {
              return const AppLoader(label: 'Loading menu items...');
            }
            if (state.status == OwnerViewStatus.failure) {
              return ErrorView(
                message: state.errorMessage ?? 'Failed to load menu items.',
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
                            value: context.read<OwnerCatalogCubit>(),
                            child: MenuItemFormScreen(restaurant: restaurant),
                          ),
                        );
                        if (context.mounted) {
                          await context.read<OwnerCatalogCubit>().load(
                            restaurant.id,
                          );
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add menu item'),
                    ),
                  ),
                ),
                Expanded(
                  child: state.menuItems.isEmpty
                      ? const EmptyView(
                          title: 'No menu items',
                          message: 'Add dishes to start receiving orders.',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          itemCount: state.menuItems.length,
                          itemBuilder: (context, index) {
                            final item = state.menuItems[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                title: Text(item.name),
                                subtitle: Text(
                                  '₹${item.price.toStringAsFixed(2)} • ${item.available ? 'Available' : 'Hidden'}',
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    if (value == 'edit') {
                                      await AppRouter.push(
                                        context,
                                        BlocProvider.value(
                                          value: context
                                              .read<OwnerCatalogCubit>(),
                                          child: MenuItemFormScreen(
                                            restaurant: restaurant,
                                            existing: item,
                                          ),
                                        ),
                                      );
                                      if (context.mounted) {
                                        await context
                                            .read<OwnerCatalogCubit>()
                                            .load(restaurant.id);
                                      }
                                    } else {
                                      try {
                                        await context
                                            .read<OwnerCatalogCubit>()
                                            .deleteMenuItem(
                                              restaurant.id,
                                              item.id,
                                            );
                                        if (context.mounted) {
                                          showSuccessSnackBar(
                                            context,
                                            'Menu item deleted.',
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
        ),
      ),
    );
  }
}
