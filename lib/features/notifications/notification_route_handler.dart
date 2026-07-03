import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/models/app_models.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../auth/auth_cubit.dart';
import '../customer/customer_repository.dart';
import '../customer/screens.dart'
    show CartCubit, OrderDetailScreen, OrdersCubit;
import '../delivery/delivery_repository.dart';
import '../delivery/screens.dart'
    show
        AvailableDeliveriesScreen,
        DeliveryOrderDetailScreen,
        DeliveryOrdersCubit;
import '../owner/owner_repository.dart';
import '../owner/screens.dart'
    show
        OwnerOrdersCubit,
        OwnerRestaurantsCubit,
        RestaurantFormScreen,
        RestaurantOrderDetailScreen;

class NotificationRouteHandler {
  static Future<void> openFromNotification(
    BuildContext context,
    NotificationModel notification,
  ) {
    return open(
      context,
      route: notification.route,
      type: notification.type,
      targetType: notification.targetType,
      targetId: notification.targetId,
    );
  }

  static Future<void> openFromPushData(
    GlobalKey<NavigatorState> navigatorKey,
    Map<String, dynamic> data,
  ) async {
    var context = navigatorKey.currentContext;
    for (var attempt = 0; attempt < 10; attempt++) {
      if (context != null &&
          context.mounted &&
          context.read<AuthCubit>().state.status != AuthStatus.initial &&
          context.read<AuthCubit>().state.status != AuthStatus.loading) {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
      context = navigatorKey.currentContext;
    }
    if (context == null) {
      return;
    }
    if (!context.mounted) {
      return;
    }
    await open(
      context,
      route: data['route']?.toString() ?? '',
      type: data['type']?.toString() ?? '',
      targetType: data['targetType']?.toString() ?? '',
      targetId: data['targetId']?.toString() ?? '',
    );
  }

  static Future<void> open(
    BuildContext context, {
    required String route,
    required String type,
    required String targetType,
    required String targetId,
  }) async {
    final normalizedRoute = route.trim();
    final normalizedType = type.trim().toUpperCase();
    final normalizedTargetType = targetType.trim().toUpperCase();
    final effectiveTargetId = targetId.isNotEmpty
        ? targetId
        : _lastPathSegment(normalizedRoute);
    final role = context.read<AuthCubit>().state.session?.role;

    if (normalizedRoute.isNotEmpty &&
        await _openRoute(context, normalizedRoute, effectiveTargetId)) {
      return;
    }
    if (!context.mounted) {
      return;
    }

    if (await _openByType(
      context,
      role: role,
      type: normalizedType,
      targetType: normalizedTargetType,
      targetId: effectiveTargetId,
    )) {
      return;
    }
    if (!context.mounted) {
      return;
    }

    showErrorSnackBar(context, 'Unable to open this notification.');
  }

  static Future<bool> _openRoute(
    BuildContext context,
    String route,
    String targetId,
  ) async {
    if (route == '/delivery/available') {
      await _openAvailableDeliveries(context);
      return true;
    }
    if (route == '/profile') {
      _openProfile(context);
      return true;
    }

    final segments = Uri.tryParse(route)?.pathSegments ?? const <String>[];
    if (segments.length >= 2 && segments.first == 'orders') {
      await _push(context, _customerOrderScope(context, segments[1]));
      return true;
    }
    if (segments.length >= 3 &&
        segments[0] == 'restaurant' &&
        segments[1] == 'orders') {
      await _openOwnerOrder(context, segments[2]);
      return true;
    }
    if (segments.length >= 3 &&
        segments[0] == 'delivery' &&
        segments[1] == 'orders') {
      await _openDeliveryOrder(context, segments[2]);
      return true;
    }
    if (segments.length >= 3 &&
        segments[0] == 'restaurant' &&
        segments[1] == 'restaurants') {
      await _openOwnerRestaurant(context, segments[2]);
      return true;
    }
    if (segments.length >= 3 && segments.first == 'admin') {
      showErrorSnackBar(
        context,
        'Admin notification screens are not available.',
      );
      return true;
    }

    if (targetId.isNotEmpty && route.contains('/orders/')) {
      await _openOrder(
        context,
        context.read<AuthCubit>().state.session?.role,
        targetId,
      );
      return true;
    }
    return false;
  }

  static Future<bool> _openByType(
    BuildContext context, {
    required UserRole? role,
    required String type,
    required String targetType,
    required String targetId,
  }) async {
    if (type == 'DELIVERY_ORDER_AVAILABLE') {
      await _openAvailableDeliveries(context);
      return true;
    }
    if (type == 'USER_SIGNED_UP' || type == 'DELIVERY_PAYOUT_TRANSFERRED') {
      _openProfile(context);
      return true;
    }
    if (type == 'RESTAURANT_CREATED' || targetType == 'RESTAURANT') {
      if (targetId.isEmpty) {
        _openProfile(context);
        return true;
      }
      await _openOwnerRestaurant(context, targetId);
      return true;
    }
    if (targetId.isNotEmpty &&
        (targetType == 'ORDER' || _orderNotificationTypes.contains(type))) {
      await _openOrder(context, role, targetId);
      return true;
    }
    return false;
  }

  static Future<void> _openAvailableDeliveries(BuildContext context) {
    return _push(
      context,
      _deliveryOrdersScope(context, const AvailableDeliveriesScreen()),
    );
  }

  static void _openProfile(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  static Future<void> _openOrder(
    BuildContext context,
    UserRole? role,
    String orderId,
  ) async {
    switch (role) {
      case UserRole.customer:
        await _push(context, _customerOrderScope(context, orderId));
      case UserRole.restaurant:
        await _openOwnerOrder(context, orderId);
      case UserRole.deliveryPartner:
        await _openDeliveryOrder(context, orderId);
      case UserRole.admin:
      case null:
        showErrorSnackBar(context, 'Please login to open this notification.');
    }
  }

  static Future<void> _openOwnerOrder(
    BuildContext context,
    String orderId,
  ) async {
    OwnerOrdersCubit? detachedCubit;
    try {
      final cubit = _ownerOrdersCubit(context);
      if (!_hasOwnerOrdersCubit(context, cubit)) {
        detachedCubit = cubit;
      }
      await cubit.load();
      if (!context.mounted) {
        return;
      }
      final order = cubit.state.orders
          .where((order) => order.id == orderId)
          .firstOrNull;
      if (order == null) {
        showErrorSnackBar(context, 'Order not found yet. Pull orders again.');
        return;
      }
      await _push(context, RestaurantOrderDetailScreen(order: order));
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      showErrorSnackBar(context, 'Restaurant orders are not ready yet.');
    } finally {
      await detachedCubit?.close();
    }
  }

  static Future<void> _openDeliveryOrder(
    BuildContext context,
    String orderId,
  ) async {
    DeliveryOrdersCubit? detachedCubit;
    try {
      final cubit = _deliveryOrdersCubit(context);
      if (!_hasDeliveryOrdersCubit(context, cubit)) {
        detachedCubit = cubit;
      }
      await cubit.load();
      if (!context.mounted) {
        return;
      }
      final orders = [
        ...cubit.state.dashboard.activeOrders,
        ...cubit.state.availableOrders,
        ...cubit.state.myOrders,
      ];
      final order = orders.where((order) => order.id == orderId).firstOrNull;
      if (order == null) {
        showErrorSnackBar(context, 'Delivery order not found yet.');
        return;
      }
      await _push(
        context,
        BlocProvider.value(
          value: cubit,
          child: DeliveryOrderDetailScreen(order: order),
        ),
      );
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      showErrorSnackBar(context, 'Delivery orders are not ready yet.');
    } finally {
      await detachedCubit?.close();
    }
  }

  static Future<void> _openOwnerRestaurant(
    BuildContext context,
    String restaurantId,
  ) async {
    OwnerRestaurantsCubit? detachedCubit;
    try {
      final cubit = _ownerRestaurantsCubit(context);
      if (!_hasOwnerRestaurantsCubit(context, cubit)) {
        detachedCubit = cubit;
      }
      await cubit.load();
      if (!context.mounted) {
        return;
      }
      final restaurant = cubit.state.restaurants
          .where((restaurant) => restaurant.id == restaurantId)
          .firstOrNull;
      if (restaurant == null) {
        showErrorSnackBar(context, 'Restaurant not found yet.');
        return;
      }
      await _push(
        context,
        BlocProvider.value(
          value: cubit,
          child: RestaurantFormScreen(existing: restaurant),
        ),
      );
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      showErrorSnackBar(context, 'Restaurant details are not ready yet.');
    } finally {
      await detachedCubit?.close();
    }
  }

  static Future<void> _push(BuildContext context, Widget screen) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => screen));
  }

  static Widget _customerOrderScope(BuildContext context, String orderId) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              CartCubit(repository: context.read<CustomerRepository>())..load(),
        ),
        BlocProvider(
          create: (_) =>
              OrdersCubit(repository: context.read<CustomerRepository>())
                ..load(),
        ),
      ],
      child: OrderDetailScreen(orderId: orderId),
    );
  }

  static Widget _deliveryOrdersScope(BuildContext context, Widget child) {
    try {
      return BlocProvider.value(
        value: context.read<DeliveryOrdersCubit>(),
        child: child,
      );
    } catch (_) {
      return BlocProvider(
        create: (_) =>
            DeliveryOrdersCubit(repository: context.read<DeliveryRepository>())
              ..load(),
        child: child,
      );
    }
  }

  static OwnerOrdersCubit _ownerOrdersCubit(BuildContext context) {
    try {
      return context.read<OwnerOrdersCubit>();
    } catch (_) {
      return OwnerOrdersCubit(repository: context.read<OwnerRepository>());
    }
  }

  static OwnerRestaurantsCubit _ownerRestaurantsCubit(BuildContext context) {
    try {
      return context.read<OwnerRestaurantsCubit>();
    } catch (_) {
      return OwnerRestaurantsCubit(repository: context.read<OwnerRepository>());
    }
  }

  static DeliveryOrdersCubit _deliveryOrdersCubit(BuildContext context) {
    try {
      return context.read<DeliveryOrdersCubit>();
    } catch (_) {
      return DeliveryOrdersCubit(
        repository: context.read<DeliveryRepository>(),
      );
    }
  }

  static bool _hasOwnerOrdersCubit(
    BuildContext context,
    OwnerOrdersCubit cubit,
  ) {
    try {
      return identical(context.read<OwnerOrdersCubit>(), cubit);
    } catch (_) {
      return false;
    }
  }

  static bool _hasDeliveryOrdersCubit(
    BuildContext context,
    DeliveryOrdersCubit cubit,
  ) {
    try {
      return identical(context.read<DeliveryOrdersCubit>(), cubit);
    } catch (_) {
      return false;
    }
  }

  static bool _hasOwnerRestaurantsCubit(
    BuildContext context,
    OwnerRestaurantsCubit cubit,
  ) {
    try {
      return identical(context.read<OwnerRestaurantsCubit>(), cubit);
    } catch (_) {
      return false;
    }
  }

  static String _lastPathSegment(String route) {
    final uri = Uri.tryParse(route);
    if (uri == null || uri.pathSegments.isEmpty) {
      return '';
    }
    return uri.pathSegments.last;
  }

  static const Set<String> _orderNotificationTypes = {
    'ORDER_PLACED',
    'PAYMENT_VERIFIED',
    'ORDER_ACCEPTED',
    'ORDER_PREPARING',
    'ORDER_READY',
    'ORDER_PICKED_UP',
    'ORDER_OUT_FOR_DELIVERY',
    'ORDER_DELIVERED',
    'ORDER_CANCELLED',
    'ORDER_CLAIMED',
    'DELIVERY_OTP_REQUESTED',
    'DELIVERY_PAYOUT_FAILED',
    'REFUND_REQUIRED',
  };
}
