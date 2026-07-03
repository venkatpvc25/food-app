import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/logging/app_logger.dart';
import '../../core/models/app_models.dart';
import '../../core/routing/app_router.dart';
import '../../core/notifications/notification_refresh_bus.dart';
import '../../core/utils/date_time_formatters.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../theme.dart';
import '../auth/auth_cubit.dart';
import '../customer/customer_repository.dart';
import '../customer/screens.dart'
    show NotificationsCubit, NotificationsScreen, NotificationsState;
import 'owner_repository.dart';

part 'cubits/owner_view_status.dart';
part 'cubits/owner_restaurants_state.dart';
part 'cubits/owner_restaurants_cubit.dart';
part 'cubits/owner_orders_state.dart';
part 'cubits/owner_orders_cubit.dart';
part 'cubits/owner_catalog_state.dart';
part 'cubits/owner_catalog_cubit.dart';
part 'cubits/owner_coupons_state.dart';
part 'cubits/owner_coupons_cubit.dart';
part 'screens/restaurant_dashboard_screen.dart';
part 'screens/restaurant_dashboard_screen_state.dart';
part 'screens/restaurant_overview_screen.dart';
part 'screens/my_restaurants_screen.dart';
part 'screens/restaurant_form_screen.dart';
part 'screens/restaurant_form_screen_state.dart';
part 'screens/category_list_screen.dart';
part 'screens/category_form_screen.dart';
part 'screens/category_form_screen_state.dart';
part 'screens/menu_item_list_screen.dart';
part 'screens/menu_item_form_screen.dart';
part 'screens/menu_item_form_screen_state.dart';
part 'screens/restaurant_orders_screen.dart';
part 'screens/coupon_management_screen.dart';
part 'screens/restaurant_order_detail_screen.dart';
part 'widgets/owner_widgets.dart';
