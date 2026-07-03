part of '../screens.dart';

class CategoryListScreen extends StatelessWidget {
  const CategoryListScreen({super.key, required this.restaurant});

  final RestaurantModel restaurant;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          OwnerCatalogCubit(repository: context.read<OwnerRepository>())
            ..load(restaurant.id),
      child: Scaffold(
        appBar: AppBar(title: Text('${restaurant.name} categories')),
        body: BlocBuilder<OwnerCatalogCubit, OwnerCatalogState>(
          builder: (context, state) {
            if (state.status == OwnerViewStatus.loading &&
                state.categories.isEmpty) {
              return const AppLoader(label: 'Loading categories...');
            }
            if (state.status == OwnerViewStatus.failure) {
              return ErrorView(
                message: state.errorMessage ?? 'Failed to load categories.',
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
                            child: CategoryFormScreen(restaurant: restaurant),
                          ),
                        );
                        if (context.mounted) {
                          await context.read<OwnerCatalogCubit>().load(
                            restaurant.id,
                          );
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add category'),
                    ),
                  ),
                ),
                Expanded(
                  child: state.categories.isEmpty
                      ? const EmptyView(
                          title: 'No categories',
                          message: 'Add a category for your menu sections.',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          itemCount: state.categories.length,
                          itemBuilder: (context, index) {
                            final category = state.categories[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                title: Text(category.name),
                                subtitle: Text(
                                  'Display order: ${category.displayOrder}',
                                ),
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    if (value == 'edit') {
                                      await AppRouter.push(
                                        context,
                                        BlocProvider.value(
                                          value: context
                                              .read<OwnerCatalogCubit>(),
                                          child: CategoryFormScreen(
                                            restaurant: restaurant,
                                            existing: category,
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
                                            .deleteCategory(
                                              restaurant.id,
                                              category.id,
                                            );
                                        if (context.mounted) {
                                          showSuccessSnackBar(
                                            context,
                                            'Category deleted.',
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
