part of '../screens.dart';

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int _currentIndex = 0;
  StreamSubscription<void>? _refreshSubscription;

  @override
  void initState() {
    super.initState();
    _refreshSubscription = context.read<NotificationRefreshBus>().stream.listen(
      (_) {
        if (!mounted) {
          return;
        }
        final authState = context.read<AuthCubit>().state;
        if (authState.status == AuthStatus.authenticated) {
          context.read<OrdersCubit>().load();
        }
      },
    );
  }

  @override
  void dispose() {
    _refreshSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final isAuthenticated = authState.status == AuthStatus.authenticated;
    final pages = isAuthenticated
        ? [
            CustomerLandingScreen(
              isAuthenticated: true,
              onBrowseRestaurants: () => setState(() => _currentIndex = 1),
            ),
            const RestaurantListScreen(),
            const CustomerOrdersScreen(),
          ]
        : [
            CustomerLandingScreen(
              isAuthenticated: false,
              onBrowseRestaurants: () => setState(() => _currentIndex = 1),
            ),
            const RestaurantListScreen(),
          ];
    final titles = isAuthenticated
        ? ['Home', 'Restaurants', 'Orders']
        : ['Home', 'Restaurants'];
    final destinations = isAuthenticated
        ? const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              label: 'Restaurants',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              label: 'Orders',
            ),
          ]
        : const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              label: 'Restaurants',
            ),
          ];
    if (_currentIndex >= pages.length) {
      _currentIndex = 0;
    }
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        title: Text(titles[_currentIndex]),
        actions: [
          const _CustomerCartAction(),
          if (isAuthenticated) const _CustomerAddressAction(),
          if (isAuthenticated) const _CustomerNotificationsAction(),
          if (isAuthenticated)
            IconButton(
              onPressed: () => context.read<AuthCubit>().logout(),
              icon: const Icon(Icons.logout),
            )
          else
            TextButton(
              onPressed: () => AppRouter.push(context, const LoginScreen()),
              child: const Text('Login'),
            ),
        ],
      ),
      body: AppTheme.decoratedPage(
        child: IndexedStack(index: _currentIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: destinations,
      ),
    );
  }
}

class _CustomerAddressAction extends StatelessWidget {
  const _CustomerAddressAction();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Addresses',
      onPressed: () => AppRouter.push(
        context,
        BlocProvider.value(
          value: context.read<AddressCubit>(),
          child: const AddressListScreen(showScaffold: true),
        ),
      ),
      icon: const Icon(Icons.location_on_outlined),
    );
  }
}

class _CustomerNotificationsAction extends StatelessWidget {
  const _CustomerNotificationsAction();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: kToolbarHeight,
      child: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          final unreadCount = state.notifications
              .where((notification) => !notification.read)
              .length;
          final badgeLabel = unreadCount > 99 ? '99+' : '$unreadCount';
          return IconButton(
            tooltip: 'Alerts',
            onPressed: () => AppRouter.push(
              context,
              BlocProvider.value(
                value: context.read<NotificationsCubit>(),
                child: const NotificationsScreen(showScaffold: true),
              ),
            ),
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text(badgeLabel),
              child: const Icon(Icons.notifications_outlined),
            ),
          );
        },
      ),
    );
  }
}
