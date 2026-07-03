import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';

import '../../core/logging/app_logger.dart';
import '../../core/models/app_models.dart';
import '../../core/notifications/notification_refresh_bus.dart';
import '../../core/widgets/app_loader.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../theme.dart';
import '../auth/auth_cubit.dart';
import '../customer/customer_repository.dart';
import '../customer/screens.dart' show NotificationsCubit, NotificationsScreen;
import 'delivery_repository.dart';
import 'models/delivery_completion_otp_response.dart';

part 'cubits/delivery_view_status.dart';
part 'cubits/delivery_orders_state.dart';
part 'cubits/delivery_orders_cubit.dart';
part 'screens/delivery_dashboard_screen.dart';
part 'screens/delivery_dashboard_screen_state.dart';
part 'screens/delivery_overview_screen.dart';
part 'screens/available_deliveries_screen.dart';
part 'screens/my_deliveries_screen.dart';
part 'screens/delivery_order_detail_screen.dart';
part 'widgets/delivery_widgets.dart';
part 'widgets/delivery_order_summary_tile.dart';

String _deliveryPayoutLabel(String status) {
  switch (status) {
    case 'WAITING_OTP':
      return 'Waiting for customer OTP';
    case 'READY_TO_TRANSFER':
      return 'Payout is being processed';
    case 'TRANSFERRED':
      return 'Payout done';
    case 'FAILED':
      return 'Payout failed, admin retry required';
    case 'NOT_READY':
    case '':
      return 'Not ready';
    default:
      return status;
  }
}
