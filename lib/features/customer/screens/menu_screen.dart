part of '../screens.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantImageUrl,
  });

  final String restaurantId;
  final String restaurantName;
  final String restaurantImageUrl;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          RestaurantDetailCubit(repository: context.read<CustomerRepository>())
            ..load(restaurantId),
      child: Scaffold(
        appBar: AppBar(
          title: Text('$restaurantName menu'),
          actions: const [_CustomerCartAction()],
        ),
        body: BlocBuilder<RestaurantDetailCubit, RestaurantDetailState>(
          builder: (context, state) {
            if (state.status == ViewStatus.loading && state.menuItems.isEmpty) {
              return const AppLoader(label: 'Loading menu...');
            }
            if (state.status == ViewStatus.failure) {
              return ErrorView(
                message: state.errorMessage ?? 'Failed to load menu.',
                onRetry: () =>
                    context.read<RestaurantDetailCubit>().load(restaurantId),
              );
            }
            final selectedCategoryId = state.selectedCategoryId ?? '';
            final menuChildCount = state.menuItems.isEmpty
                ? 0
                : state.menuItems.length * 2 - 1;
            return CustomScrollView(
              key: PageStorageKey<String>('restaurant-menu-$restaurantId'),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Stack(
                      children: [
                        _RoundedNetworkImage(
                          imageUrl: restaurantImageUrl,
                          width: double.infinity,
                          height: 180,
                          borderRadius: 28,
                          icon: Icons.restaurant_menu_rounded,
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 16,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.34),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  restaurantName,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(color: Colors.white),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Browse signature dishes and add them straight to your cart.',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 56,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: const Text('All'),
                            selected: selectedCategoryId.isEmpty,
                            onSelected: (_) => context
                                .read<RestaurantDetailCubit>()
                                .load(restaurantId),
                          ),
                        ),
                        ...state.categories.map(
                          (category) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(category.name),
                              selected: selectedCategoryId == category.id,
                              onSelected: (_) => context
                                  .read<RestaurantDetailCubit>()
                                  .load(restaurantId, categoryId: category.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.menuItems.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyView(
                      title: 'No menu items',
                      message: 'This restaurant has no menu items yet.',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        if (index.isOdd) {
                          return const SizedBox(height: 12);
                        }
                        final item = state.menuItems[index ~/ 2];
                        return _MenuItemCard(
                          item: item,
                          onAdd: item.available
                              ? () => _addMenuItem(context, item)
                              : null,
                        );
                      }, childCount: menuChildCount),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _addMenuItem(BuildContext context, MenuItemModel item) async {
    final cartCubit = context.read<CartCubit>();
    final cart = cartCubit.state.cart;
    var replaceExisting = false;
    if (cart.items.isNotEmpty && cart.restaurantId != restaurantId) {
      replaceExisting =
          await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Start new cart?'),
              content: const Text(
                'Your cart already has items from another restaurant. Clear it and start a new cart?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Clear cart'),
                ),
              ],
            ),
          ) ??
          false;
      if (!replaceExisting) {
        return;
      }
    }
    await cartCubit.addMenuItem(
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      item: item,
      replaceExisting: replaceExisting,
    );
    if (context.mounted) {
      final cartState = cartCubit.state;
      if (cartState.status == ViewStatus.failure) {
        showErrorSnackBar(
          context,
          cartState.errorMessage ?? 'Failed to add item.',
        );
      } else {
        showSuccessSnackBar(context, '${item.name} added to cart');
      }
    }
  }
}

class _MenuItemCard extends StatelessWidget {
  const _MenuItemCard({required this.item, required this.onAdd});

  final MenuItemModel item;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final description = item.description.trim().isEmpty
        ? 'Chef-selected favorite from this kitchen.'
        : item.description.trim();
    final foodColor = item.veg ? AppTheme.moss : AppTheme.emberRed;
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: AppTheme.pureWhite.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.borderGray),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A30160C),
              blurRadius: 22,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: _RoundedNetworkImage(
                    imageUrl: item.imageUrl,
                    width: double.infinity,
                    height: double.infinity,
                    borderRadius: 8,
                    icon: item.veg
                        ? Icons.eco_rounded
                        : Icons.dinner_dining_rounded,
                  ),
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: _MenuBadge(
                    color: foodColor,
                    icon: item.veg ? Icons.eco_rounded : Icons.circle,
                    label: item.veg ? 'Veg' : 'Non-veg',
                  ),
                ),
                if (!item.available)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.44),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: _MenuBadge(
                          color: AppTheme.emberRed,
                          icon: Icons.pause_circle_outline,
                          label: 'Unavailable',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: AppTheme.ink,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '₹${item.price.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppTheme.emberRed,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.darkCarbon.withValues(alpha: 0.78),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _MenuInfoChip(
                        icon: Icons.star_rounded,
                        label: item.ratingCount == 0
                            ? 'New'
                            : '${item.averageRating.toStringAsFixed(1)} (${item.ratingCount})',
                        color: AppTheme.saffronGold,
                      ),
                      const SizedBox(width: 8),
                      _MenuInfoChip(
                        icon: Icons.bolt_rounded,
                        label: item.available ? 'Available' : 'Paused',
                        color: item.available
                            ? AppTheme.moss
                            : AppTheme.emberRed,
                      ),
                      const SizedBox(width: 8),
                      _MenuInfoChip(
                        icon: Icons.restaurant_rounded,
                        label: 'Fresh',
                        color: AppTheme.moss,
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: onAdd,
                        icon: const Icon(Icons.add_shopping_cart_rounded),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuBadge extends StatelessWidget {
  const _MenuBadge({
    required this.color,
    required this.icon,
    required this.label,
  });

  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuInfoChip extends StatelessWidget {
  const _MenuInfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Flexible(
      fit: FlexFit.loose,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: AppTheme.cream.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.borderGray),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
