part of '../screens.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({
    super.key,
    this.showScaffold = false,
    this.initialCouponCode = '',
  });

  final bool showScaffold;
  final String initialCouponCode;

  @override
  Widget build(BuildContext context) {
    final isAuthenticated =
        context.watch<AuthCubit>().state.status == AuthStatus.authenticated;
    final content = BlocConsumer<CartCubit, CartState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage &&
          current.errorMessage != null,
      listener: (context, state) {
        showErrorSnackBar(context, state.errorMessage ?? 'Cart action failed.');
      },
      builder: (context, state) {
        if (state.status == ViewStatus.loading && state.cart.isEmpty) {
          return const AppLoader(label: 'Loading cart...');
        }
        if (state.status == ViewStatus.failure) {
          return ErrorView(
            message: state.errorMessage ?? 'Failed to load cart.',
            onRetry: () => context.read<CartCubit>().load(),
          );
        }
        if (state.cart.isEmpty) {
          return const EmptyView(
            title: 'Your cart is empty',
            message: 'Add a few dishes from a restaurant to start checkout.',
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _buildCartReceipt(context, state.cart, isAuthenticated),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                AppRouter.push(
                  context,
                  CheckoutScreen(
                    cartCubit: context.read<CartCubit>(),
                    addressCubit: isAuthenticated
                        ? context.read<AddressCubit>()
                        : null,
                    ordersCubit: isAuthenticated
                        ? context.read<OrdersCubit>()
                        : null,
                    initialCouponCode: initialCouponCode,
                  ),
                );
              },
              child: const Text('Go to checkout'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () async {
                await context.read<CartCubit>().clear();
                if (context.mounted &&
                    context.read<CartCubit>().state.status ==
                        ViewStatus.success) {
                  showSuccessSnackBar(context, 'Cart cleared.');
                }
              },
              child: const Text('Clear cart'),
            ),
          ],
        );
      },
    );
    if (!showScaffold) {
      return content;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: AppTheme.decoratedPage(child: content),
    );
  }

  Widget _buildCartReceipt(
    BuildContext context,
    CartModel cart,
    bool isAuthenticated,
  ) {
    final restaurantName = cart.restaurantName.isEmpty
        ? 'Current cart'
        : cart.restaurantName;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderGray),
        boxShadow: const [
          BoxShadow(
            color: Color(0x146C3117),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppTheme.darkCarbon,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.receipt_long,
                  color: AppTheme.pureWhite,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurantName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAuthenticated
                          ? 'Account checkout receipt'
                          : 'Guest checkout receipt',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.moss,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${cart.items.length} items',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppTheme.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDashedDivider(),
          const SizedBox(height: 8),
          ...cart.items.map((item) => _buildReceiptItem(context, item)),
          const SizedBox(height: 8),
          _buildDashedDivider(),
          const SizedBox(height: 12),
          _buildTotalRow(
            context,
            label: 'Subtotal',
            value: '₹${cart.subtotal.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 8),
          _buildTotalRow(context, label: 'Payment', value: 'Online'),
          const SizedBox(height: 10),
          _buildTotalRow(
            context,
            label: 'Total',
            value: '₹${cart.subtotal.toStringAsFixed(2)}',
            strong: true,
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptItem(BuildContext context, CartItemModel item) {
    final quantityLabel = item.quantity > 99 ? '99+' : '${item.quantity}';
    final lineQuantityLabel = '$quantityLabel x';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 34,
                child: Text(
                  lineQuantityLabel,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.ink,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '₹${item.lineTotal.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '₹${item.price.toStringAsFixed(2)} each',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const Spacer(),
              _buildQuantityButton(
                icon: Icons.remove,
                onPressed: () => context.read<CartCubit>().updateItem(
                  item.id,
                  item.quantity - 1,
                ),
              ),
              SizedBox(
                width: 34,
                child: Text(
                  quantityLabel,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              _buildQuantityButton(
                icon: Icons.add,
                onPressed: item.quantity >= 99
                    ? null
                    : () => context.read<CartCubit>().updateItem(
                        item.id,
                        item.quantity + 1,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: 34,
      height: 34,
      child: IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
      ),
    );
  }

  Widget _buildTotalRow(
    BuildContext context, {
    required String label,
    required String value,
    bool strong = false,
  }) {
    final style = strong
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: style?.copyWith(
              color: AppTheme.darkCarbon,
              fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
        Text(
          value,
          style: style?.copyWith(
            color: AppTheme.ink,
            fontWeight: strong ? FontWeight.w900 : FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildDashedDivider() {
    return Row(
      children: List.generate(
        18,
        (index) => Expanded(
          child: Container(
            height: 1,
            margin: EdgeInsets.only(right: index == 17 ? 0 : 5),
            color: AppTheme.borderGray,
          ),
        ),
      ),
    );
  }
}
