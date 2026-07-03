import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/models/app_models.dart';
import 'core/network/api_client.dart';
import 'core/notifications/notification_refresh_bus.dart';
import 'core/notifications/push_notification_service.dart';
import 'core/storage/token_storage.dart';
import 'core/widgets/app_snack_bar.dart';
import 'features/auth/auth_cubit.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/screens.dart';
import 'features/customer/customer_repository.dart';
import 'features/customer/screens.dart';
import 'features/delivery/delivery_repository.dart';
import 'features/delivery/screens.dart';
import 'features/notifications/notification_route_handler.dart';
import 'features/owner/owner_repository.dart';
import 'features/owner/screens.dart';
import 'theme.dart';

final appNavigatorKey = GlobalKey<NavigatorState>();

class FoodOrderApp extends StatelessWidget {
  const FoodOrderApp({super.key, required this.tokenStorage});

  final TokenStorage tokenStorage;

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient(tokenStorage: tokenStorage);
    final notificationRefreshBus = NotificationRefreshBus();
    final pushNotificationService = PushNotificationService(
      apiClient: apiClient,
      tokenStorage: tokenStorage,
    );
    unawaited(
      pushNotificationService.initialize(
        onNotificationTap: (data) =>
            NotificationRouteHandler.openFromPushData(appNavigatorKey, data),
        onForegroundMessage: notificationRefreshBus.refresh,
      ),
    );
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: tokenStorage),
        RepositoryProvider.value(value: apiClient),
        RepositoryProvider.value(value: notificationRefreshBus),
        RepositoryProvider.value(value: pushNotificationService),
        RepositoryProvider(
          create: (_) =>
              AuthRepository(apiClient: apiClient, tokenStorage: tokenStorage),
        ),
        RepositoryProvider(
          create: (_) => CustomerRepository(
            apiClient: apiClient,
            tokenStorage: tokenStorage,
            pushNotificationService: pushNotificationService,
          ),
        ),
        RepositoryProvider(
          create: (_) => OwnerRepository(apiClient: apiClient),
        ),
        RepositoryProvider(
          create: (_) => DeliveryRepository(apiClient: apiClient),
        ),
      ],
      child: BlocProvider(
        create: (context) => AuthCubit(
          repository: context.read<AuthRepository>(),
          pushNotificationService: context.read<PushNotificationService>(),
        )..restoreSession(),
        child: MaterialApp(
          title: 'Food Order',
          theme: AppTheme.lightTheme,
          debugShowCheckedModeBanner: false,
          navigatorKey: appNavigatorKey,
          home: const _AppGate(),
        ),
      ),
    );
  }
}

class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        final message = state.errorMessage;
        if (message != null && message.isNotEmpty) {
          showErrorSnackBar(context, message);
        }
      },
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.initial:
          case AuthStatus.loading:
            return const SplashScreen();
          case AuthStatus.unauthenticated:
            return _customerHome(context, isAuthenticated: false);
          case AuthStatus.authenticated:
            return _roleHome(context, state.session?.role);
        }
      },
    );
  }

  Widget _roleHome(BuildContext context, UserRole? role) {
    switch (role) {
      case UserRole.customer:
        return _customerHome(context, isAuthenticated: true);
      case UserRole.restaurant:
        return const RestaurantDashboardScreen();
      case UserRole.deliveryPartner:
        return const DeliveryDashboardScreen();
      case UserRole.admin:
      case null:
        return const LoginScreen();
    }
  }

  Widget _customerHome(BuildContext context, {required bool isAuthenticated}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => RestaurantListCubit(
            repository: context.read<CustomerRepository>(),
          )..load(),
        ),
        BlocProvider(
          create: (_) =>
              CartCubit(repository: context.read<CustomerRepository>())..load(),
        ),
        BlocProvider(
          create: (_) => CustomerCouponsCubit(
            repository: context.read<CustomerRepository>(),
          )..load(),
        ),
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
        if (isAuthenticated)
          BlocProvider(
            create: (_) => NotificationsCubit(
              repository: context.read<CustomerRepository>(),
              refreshBus: context.read<NotificationRefreshBus>(),
            )..load(),
          ),
      ],
      child: const CustomerHomeScreen(),
    );
  }
}
