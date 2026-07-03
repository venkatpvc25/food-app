part of '../screens.dart';

class _CustomerCartAction extends StatelessWidget {
  const _CustomerCartAction();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: kToolbarHeight,
      child: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          final itemCount = state.cart.items.fold<int>(
            0,
            (total, item) => total + item.quantity,
          );
          final badgeLabel = itemCount > 99 ? '99+' : '$itemCount';
          return IconButton(
            tooltip: 'Cart',
            onPressed: () => _openCustomerCart(context),
            icon: Badge(
              isLabelVisible: itemCount > 0,
              label: Text(badgeLabel),
              child: const Icon(Icons.shopping_bag_rounded),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _openCustomerCart(BuildContext context) {
  final isAuthenticated =
      context.read<AuthCubit>().state.status == AuthStatus.authenticated;
  return AppRouter.push(
    context,
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: context.read<CartCubit>()),
        BlocProvider.value(value: context.read<CustomerCouponsCubit>()),
        if (isAuthenticated)
          BlocProvider(
            create: (_) =>
                AddressCubit(repository: context.read<CustomerRepository>())
                  ..load(),
          ),
        if (isAuthenticated)
          BlocProvider(
            create: (_) =>
                OrdersCubit(repository: context.read<CustomerRepository>())
                  ..load(),
          ),
      ],
      child: CartScreen(
        showScaffold: true,
        initialCouponCode: context
            .read<CustomerCouponsCubit>()
            .state
            .selectedCouponCode,
      ),
    ),
  );
}
