part of '../screens.dart';

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RestaurantListCubit, RestaurantListState>(
      builder: (context, state) {
        return RefreshIndicator(
          onRefresh: () =>
              context.read<RestaurantListCubit>().load(search: state.search),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              _buildSearchPanel(context),
              const SizedBox(height: 16),
              if (state.status == ViewStatus.loading &&
                  state.restaurants.isEmpty)
                const SizedBox(
                  height: 280,
                  child: AppLoader(label: 'Loading restaurants...'),
                )
              else if (state.status == ViewStatus.failure)
                SizedBox(
                  height: 320,
                  child: ErrorView(
                    message:
                        state.errorMessage ?? 'Failed to load restaurants.',
                    onRetry: () => context.read<RestaurantListCubit>().load(
                      search: state.search,
                    ),
                  ),
                )
              else if (state.restaurants.isEmpty)
                SizedBox(
                  height: 320,
                  child: EmptyView(
                    title: 'No restaurants found',
                    message: 'Try another search term or refresh the list.',
                    action: OutlinedButton(
                      onPressed: () =>
                          context.read<RestaurantListCubit>().load(),
                      child: const Text('Reload'),
                    ),
                  ),
                )
              else
                ...state.restaurants.expand(
                  (restaurant) => [
                    _RestaurantCard(
                      restaurant: restaurant,
                      onTap: () => _openRestaurantMenu(context, restaurant),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchPanel(BuildContext context) {
    return Container(
      decoration: AppTheme.glassCardDecoration(radius: 8),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search pizza, biryani, desserts, ramen...',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: (value) => context.read<RestaurantListCubit>().load(
                search: value.trim(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filled(
            tooltip: 'Search',
            onPressed: () => context.read<RestaurantListCubit>().load(
              search: _searchController.text.trim(),
            ),
            icon: const Icon(Icons.search),
          ),
        ],
      ),
    );
  }

  void _openRestaurantMenu(BuildContext context, RestaurantModel restaurant) {
    AppRouter.push(
      context,
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<CartCubit>()),
          BlocProvider.value(value: context.read<CustomerCouponsCubit>()),
        ],
        child: MenuScreen(
          restaurantId: restaurant.id,
          restaurantName: restaurant.name,
          restaurantImageUrl: restaurant.imageUrl,
        ),
      ),
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  const _RestaurantCard({required this.restaurant, required this.onTap});

  final RestaurantModel restaurant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final description = restaurant.description.trim().isEmpty
        ? 'Freshly prepared favorites from this kitchen.'
        : restaurant.description.trim();
    final statusColor = restaurant.open ? AppTheme.moss : AppTheme.emberRed;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          decoration: BoxDecoration(
            color: AppTheme.pureWhite.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.borderGray),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A30160C),
                blurRadius: 24,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 8.5,
                    child: _RoundedNetworkImage(
                      imageUrl: restaurant.imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      borderRadius: 8,
                      icon: Icons.storefront_rounded,
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppTheme.pureWhite.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.circle, size: 8, color: statusColor),
                            const SizedBox(width: 6),
                            Text(
                              restaurant.open ? 'Open now' : 'Paused',
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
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
                    Text(
                      restaurant.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.darkCarbon.withValues(alpha: 0.78),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: AppTheme.emberRed,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            restaurant.address,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppTheme.darkCarbon.withValues(
                                    alpha: 0.72,
                                  ),
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _RestaurantMetaChip(
                          icon: Icons.star_rounded,
                          label: restaurant.ratingCount == 0
                              ? 'New'
                              : '${restaurant.averageRating.toStringAsFixed(1)} (${restaurant.ratingCount})',
                        ),
                        const _RestaurantMetaChip(
                          icon: Icons.restaurant_menu_rounded,
                          label: 'Menu ready',
                        ),
                        const _RestaurantMetaChip(
                          icon: Icons.payments_outlined,
                          label: 'Online pay',
                        ),
                        FilledButton.icon(
                          onPressed: onTap,
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('View menu'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestaurantMetaChip extends StatelessWidget {
  const _RestaurantMetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.cream.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppTheme.moss),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppTheme.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
