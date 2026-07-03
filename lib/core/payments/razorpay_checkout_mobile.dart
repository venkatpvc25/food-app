import 'dart:async';

import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../models/app_models.dart';
import 'razorpay_payment_response.dart';

Future<RazorpayPaymentResponse> openRazorpayCheckoutPlatform({
  required RazorpayCheckoutModel checkout,
  required String name,
  required String description,
}) {
  final completer = Completer<RazorpayPaymentResponse>();
  final razorpay = Razorpay();

  void finishWithError(Object error) {
    if (!completer.isCompleted) {
      completer.completeError(error);
    }
  }

  razorpay
    ..on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) {
      if (!completer.isCompleted) {
        completer.complete(
          RazorpayPaymentResponse(
            razorpayOrderId: response.orderId ?? checkout.razorpayOrderId,
            razorpayPaymentId: response.paymentId ?? '',
            razorpaySignature: response.signature ?? '',
          ),
        );
      }
    })
    ..on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
      finishWithError(
        StateError(response.message ?? 'Payment failed or was cancelled.'),
      );
    })
    ..on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse response) {
      finishWithError(
        StateError(
          'External wallet ${response.walletName ?? ''} is not supported.',
        ),
      );
    });

  final options = <String, Object?>{
    'key': checkout.keyId,
    'amount': checkout.amount,
    'currency': checkout.currency,
    'name': name,
    'description': description,
    'order_id': checkout.razorpayOrderId,
  };

  try {
    razorpay.open(options);
  } catch (error) {
    finishWithError(error);
  }

  return completer.future.whenComplete(razorpay.clear);
}
