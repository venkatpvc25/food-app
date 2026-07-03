part of '../screens.dart';

class AddressListScreen extends StatelessWidget {
  const AddressListScreen({super.key, this.showScaffold = false});

  final bool showScaffold;

  @override
  Widget build(BuildContext context) {
    final content = BlocConsumer<AddressCubit, AddressState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage &&
          current.errorMessage != null,
      listener: (context, state) {
        showErrorSnackBar(
          context,
          state.errorMessage ?? 'Address action failed.',
        );
      },
      builder: (context, state) {
        if (state.status == ViewStatus.loading && state.addresses.isEmpty) {
          return const AppLoader(label: 'Loading addresses...');
        }
        if (state.status == ViewStatus.failure) {
          return ErrorView(
            message: state.errorMessage ?? 'Failed to load addresses.',
            onRetry: () => context.read<AddressCubit>().load(),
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
                        value: context.read<AddressCubit>(),
                        child: const AddressFormScreen(),
                      ),
                    );
                    if (context.mounted) {
                      await context.read<AddressCubit>().load();
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add address'),
                ),
              ),
            ),
            Expanded(
              child: state.addresses.isEmpty
                  ? const EmptyView(
                      title: 'No addresses',
                      message: 'Add an address so you can place orders.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: state.addresses.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final address = state.addresses[index];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            title: Text(address.title),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '${address.addressLine1}, ${address.addressLine2}, ${address.city}, ${address.state}',
                              ),
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  await AppRouter.push(
                                    context,
                                    BlocProvider.value(
                                      value: context.read<AddressCubit>(),
                                      child: AddressFormScreen(
                                        existing: address,
                                      ),
                                    ),
                                  );
                                  if (context.mounted) {
                                    await context.read<AddressCubit>().load();
                                  }
                                } else {
                                  final cubit = context.read<AddressCubit>();
                                  await cubit.delete(address.id);
                                  if (context.mounted &&
                                      cubit.state.status ==
                                          ViewStatus.success) {
                                    showSuccessSnackBar(
                                      context,
                                      'Address deleted.',
                                    );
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
    );
    if (!showScaffold) {
      return content;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Addresses')),
      body: AppTheme.decoratedPage(child: content),
    );
  }
}
