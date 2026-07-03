part of '../screens.dart';

class MyDeliveriesScreen extends StatelessWidget {
  const MyDeliveriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveryOrdersCubit, DeliveryOrdersState>(
      builder: (context, state) {
        if (state.status == DeliveryViewStatus.loading &&
            state.myOrders.isEmpty) {
          return const AppLoader(label: 'Loading your deliveries...');
        }
        if (state.status == DeliveryViewStatus.failure) {
          return ErrorView(
            message: state.errorMessage ?? 'Failed to load claimed orders.',
            onRetry: () => context.read<DeliveryOrdersCubit>().load(),
          );
        }
        if (state.myOrders.isEmpty) {
          return const EmptyView(
            title: 'No claimed deliveries',
            message: 'Claim a delivery to start tracking it here.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.myOrders.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final order = state.myOrders[index];
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(order.orderNumber),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '${order.restaurantName} • ${order.status}\n'
                    'Charge ₹${order.deliveryCharge.toStringAsFixed(2)} • '
                    'Tip ₹${order.deliveryTipAmount.toStringAsFixed(2)}\n'
                    'Payout ₹${order.deliveryPartnerPayoutAmount.toStringAsFixed(2)} • '
                    '${_deliveryPayoutLabel(order.deliveryPayoutStatus)}',
                  ),
                ),
                trailing: _actionButton(context, order),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DeliveryOrderDetailScreen(order: order),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _pickupOrder(BuildContext context, String orderId) async {
    try {
      await context.read<DeliveryOrdersCubit>().pickup(orderId);
      if (context.mounted) {
        showSuccessSnackBar(context, 'Order marked picked up.');
      }
    } catch (error) {
      if (context.mounted) {
        showErrorSnackBar(context, error.toString());
      }
    }
  }

  Future<void> _markDelivered(BuildContext context, OrderModel order) async {
    final cubit = context.read<DeliveryOrdersCubit>();
    try {
      final otp = await cubit.requestDeliveryOtp(order.id);
      if (!context.mounted) {
        return;
      }
      final verificationCode = await _showDeliveryOtpDialog(context, otp);
      if (!context.mounted || verificationCode == null) {
        return;
      }
      await cubit.delivered(
        orderId: order.id,
        verificationCode: verificationCode,
      );
      if (context.mounted) {
        showSuccessSnackBar(context, 'Order marked delivered.');
      }
    } catch (error) {
      if (context.mounted) {
        showErrorSnackBar(context, error.toString());
      }
    }
  }

  Future<String?> _showDeliveryOtpDialog(
    BuildContext context,
    DeliveryCompletionOtpResponse otp,
  ) {
    final controller = TextEditingController(
      text: otp.debugVerificationCode ?? '',
    );
    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Customer OTP'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Sent to ${otp.phone}. Expires in ${otp.expiresInSeconds}s.',
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Verification code',
                  counterText: '',
                ),
                onSubmitted: (_) =>
                    _submitDeliveryOtp(dialogContext, controller),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => _submitDeliveryOtp(dialogContext, controller),
              child: const Text('Submit'),
            ),
          ],
        );
      },
    ).whenComplete(controller.dispose);
  }

  void _submitDeliveryOtp(
    BuildContext context,
    TextEditingController controller,
  ) {
    final code = controller.text.trim();
    if (code.length != 6) {
      showErrorSnackBar(context, 'Enter the 6-digit customer OTP.');
      return;
    }
    Navigator.of(context).pop(code);
  }

  Widget _actionButton(BuildContext context, OrderModel order) {
    if (order.status == 'DELIVERED') {
      return const Icon(Icons.check_circle_outline);
    }
    if (order.status == 'OUT_FOR_DELIVERY' || order.status == 'PICKED_UP') {
      return FilledButton.tonal(
        onPressed: () => _markDelivered(context, order),
        child: const Text('Delivered'),
      );
    }
    return FilledButton.tonal(
      onPressed: () => _pickupOrder(context, order.id),
      child: const Text('Picked up'),
    );
  }
}
