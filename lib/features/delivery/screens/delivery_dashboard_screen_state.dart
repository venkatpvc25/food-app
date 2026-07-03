part of '../screens.dart';

class _DeliveryDashboardScreenState extends State<DeliveryDashboardScreen> {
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
          create: (_) => DeliveryOrdersCubit(
            repository: context.read<DeliveryRepository>(),
          )..load(),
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
            _DeliveryOverviewScreen(
              onOpenAvailable: () => setState(() => _currentIndex = 1),
            ),
            const AvailableDeliveriesScreen(),
            const MyDeliveriesScreen(),
            const NotificationsScreen(),
          ];
          final titles = [
            'Dashboard',
            'Available Orders',
            'My Deliveries',
            'Notifications',
          ];
          return Scaffold(
            extendBody: true,
            appBar: AppBar(
              title: Text(titles[_currentIndex]),
              actions: [
                IconButton(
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
                                  'Move fast, deliver warm, look sharp',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Claim routes, track your live queue, and keep every handoff smooth from pickup to doorstep.',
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
                              Icons.two_wheeler_rounded,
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
                  icon: Icon(Icons.local_shipping_outlined),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.assignment_outlined),
                  label: 'Available',
                ),
                NavigationDestination(
                  icon: Icon(Icons.route_outlined),
                  label: 'My Deliveries',
                ),
                NavigationDestination(
                  icon: Icon(Icons.notifications_outlined),
                  label: 'Alerts',
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _bindOrderRefresh(BuildContext context) {
    final ordersCubit = context.read<DeliveryOrdersCubit>();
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
}
