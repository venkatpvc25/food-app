part of '../screens.dart';

class CustomerLandingScreen extends StatelessWidget {
  const CustomerLandingScreen({
    super.key,
    required this.isAuthenticated,
    required this.onBrowseRestaurants,
  });

  final bool isAuthenticated;
  final VoidCallback onBrowseRestaurants;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Container(
          decoration: AppTheme.glassCardDecoration(radius: 8),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: AppTheme.heroGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isAuthenticated
                    ? 'Your next bite is a tap away'
                    : 'Discover the city\'s most irresistible menus',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                isAuthenticated
                    ? 'From craving to checkout, your table is already set.'
                    : 'Browse freely, build a guest cart, and checkout only when you are hungry enough.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: onBrowseRestaurants,
                    icon: const Icon(Icons.storefront_rounded),
                    label: const Text('Browse restaurants'),
                  ),
                  if (!isAuthenticated)
                    OutlinedButton.icon(
                      onPressed: () =>
                          AppRouter.push(context, const LoginScreen()),
                      icon: const Icon(Icons.badge_outlined),
                      label: const Text('Restaurant / delivery login'),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildSectionTitle(context, 'Why order here'),
        const SizedBox(height: 10),
        _buildFeatureRow(
          context,
          icon: Icons.restaurant_menu_rounded,
          title: 'Curated restaurant menus',
          message: 'Browse open kitchens, photos, prices, and fresh menus.',
        ),
        const SizedBox(height: 10),
        _buildFeatureRow(
          context,
          icon: Icons.shopping_bag_outlined,
          title: 'Guest cart first',
          message: 'Add items before signup and verify only at checkout.',
        ),
        const SizedBox(height: 10),
        _buildFeatureRow(
          context,
          icon: Icons.payments_outlined,
          title: 'Online payment ready',
          message: 'Checkout with Razorpay and track your order after payment.',
        ),
        const SizedBox(height: 18),
        _buildSectionTitle(context, 'Coupons and offers'),
        const SizedBox(height: 10),
        _buildCoupons(context),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
    );
  }

  Widget _buildFeatureRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.pureWhite.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.cream,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.borderGray),
            ),
            child: Icon(icon, color: AppTheme.emberRed),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppTheme.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(message),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoupons(BuildContext context) {
    return BlocBuilder<CustomerCouponsCubit, CustomerCouponsState>(
      builder: (context, state) {
        if (state.status == ViewStatus.loading && state.coupons.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: AppLoader(label: 'Loading coupons...'),
          );
        }
        if (state.status == ViewStatus.failure && state.coupons.isEmpty) {
          return ErrorView(
            message: state.errorMessage ?? 'Failed to load coupons.',
            onRetry: () => context.read<CustomerCouponsCubit>().load(),
          );
        }
        final activeCoupons = state.coupons
            .where((coupon) => coupon.active)
            .toList();
        if (activeCoupons.isEmpty) {
          return const EmptyView(
            title: 'No coupons right now',
            message:
                'Fresh offers from the platform and restaurants will appear here.',
          );
        }
        final platformCoupons = activeCoupons
            .where((coupon) => coupon.restaurantId.isEmpty)
            .toList();
        final restaurantCoupons = activeCoupons
            .where((coupon) => coupon.restaurantId.isNotEmpty)
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (platformCoupons.isNotEmpty) ...[
              _buildCouponGroupTitle(context, 'Platform coupons'),
              const SizedBox(height: 8),
              ...platformCoupons
                  .take(4)
                  .map(
                    (coupon) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildCouponCard(
                        coupon: coupon,
                        icon: Icons.local_offer_outlined,
                        sourceLabel: 'Admin offer',
                        onSelected: (code) => context
                            .read<CustomerCouponsCubit>()
                            .selectCoupon(code),
                      ),
                    ),
                  ),
            ],
            if (restaurantCoupons.isNotEmpty) ...[
              if (platformCoupons.isNotEmpty) const SizedBox(height: 4),
              _buildCouponGroupTitle(context, 'Restaurant coupons'),
              const SizedBox(height: 8),
              ...restaurantCoupons
                  .take(6)
                  .map(
                    (coupon) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildCouponCard(
                        coupon: coupon,
                        icon: Icons.storefront_outlined,
                        sourceLabel: 'Restaurant offer',
                        onSelected: (code) => context
                            .read<CustomerCouponsCubit>()
                            .selectCoupon(code),
                      ),
                    ),
                  ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildCouponGroupTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: AppTheme.ink,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  Widget _buildCouponCard({
    required CouponModel coupon,
    required IconData icon,
    required String sourceLabel,
    required ValueChanged<String> onSelected,
  }) {
    return _CouponOfferCard(
      coupon: coupon,
      icon: icon,
      sourceLabel: sourceLabel,
      onSelected: onSelected,
    );
  }
}
