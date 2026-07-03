part of '../screens.dart';

class _RestaurantDashboardScreenState extends State<RestaurantDashboardScreen> {
  int _currentIndex = 0;
  StreamSubscription<void>? _refreshSubscription;

  @override
  void dispose() {
    _refreshSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              OwnerRestaurantsCubit(repository: context.read<OwnerRepository>())
                ..load(),
        ),
        BlocProvider(
          create: (_) =>
              OwnerOrdersCubit(repository: context.read<OwnerRepository>())
                ..load(),
        ),
        BlocProvider(
          create: (_) =>
              OwnerCouponsCubit(repository: context.read<OwnerRepository>()),
        ),
        BlocProvider(
          create: (_) => NotificationsCubit(
            repository: context.read<CustomerRepository>(),
            refreshBus: context.read<NotificationRefreshBus>(),
          )..load(),
        ),
      ],
      child: Builder(
        builder: (context) {
          _bindOrderRefresh(context);
          final pages = [
            const _RestaurantOverviewScreen(),
            const MyRestaurantsScreen(),
            const RestaurantOrdersScreen(),
            const CouponManagementScreen(),
          ];
          final titles = ['Dashboard', 'My Restaurants', 'Orders', 'Coupons'];
          return Scaffold(
            extendBody: true,
            appBar: AppBar(
              title: Text(titles[_currentIndex]),
              actions: [
                _buildAlertsAction(context),
                IconButton(
                  tooltip: 'Logout',
                  onPressed: () => context.read<AuthCubit>().logout(),
                  icon: const Icon(Icons.logout),
                ),
              ],
            ),
            body: AppTheme.decoratedPage(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                    child: Container(
                      decoration: AppTheme.glassCardDecoration(radius: 30),
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Run your kitchen like a headline brand',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Menus, orders, prep flow, and store presence all tuned from one stylish command desk.',
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              gradient: AppTheme.heroGradient,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.storefront_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: IndexedStack(index: _currentIndex, children: pages),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (value) =>
                  setState(() => _currentIndex = value),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.store_outlined),
                  label: 'Restaurants',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  label: 'Orders',
                ),
                NavigationDestination(
                  icon: Icon(Icons.confirmation_number_outlined),
                  label: 'Coupons',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _bindOrderRefresh(BuildContext context) {
    final ordersCubit = context.read<OwnerOrdersCubit>();
    _refreshSubscription ??= context
        .read<NotificationRefreshBus>()
        .stream
        .listen((_) {
          if (!mounted) {
            return;
          }
          ordersCubit.load();
        });
  }

  Widget _buildAlertsAction(BuildContext context) {
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        final unreadCount = state.notifications
            .where((notification) => !notification.read)
            .length;
        return IconButton(
          tooltip: 'Alerts',
          onPressed: () => _openAlerts(context),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_outlined),
              if (unreadCount > 0)
                Positioned(
                  right: -3,
                  top: -3,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.emberRed,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      unreadCount > 9 ? '9+' : '$unreadCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.pureWhite,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _openAlerts(BuildContext context) {
    AppRouter.push(
      context,
      BlocProvider<NotificationsCubit>.value(
        value: context.read<NotificationsCubit>()..load(),
        child: const NotificationsScreen(showScaffold: true),
      ),
    );
  }
}
