// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:async';
import 'dart:html' as html;
import 'dart:js' as js;

import '../models/app_models.dart';
import 'razorpay_payment_response.dart';

Future<RazorpayPaymentResponse> openRazorpayCheckoutPlatform({
  required RazorpayCheckoutModel checkout,
  required String name,
  required String description,
}) async {
  await _loadCheckoutScript();
  final razorpay = js.context['Razorpay'];
  if (razorpay == null) {
    throw StateError('Razorpay Checkout could not be loaded.');
  }

  final completer = Completer<RazorpayPaymentResponse>();
  final options = js.JsObject.jsify({
    'key': checkout.keyId,
    'amount': checkout.amount,
    'currency': checkout.currency,
    'name': name,
    'description': description,
    'order_id': checkout.razorpayOrderId,
    'handler': (response) {
      final paymentResponse = js.JsObject.fromBrowserObject(response);
      if (!completer.isCompleted) {
        completer.complete(
          RazorpayPaymentResponse(
            razorpayOrderId:
                paymentResponse['razorpay_order_id']?.toString() ?? '',
            razorpayPaymentId:
                paymentResponse['razorpay_payment_id']?.toString() ?? '',
            razorpaySignature:
                paymentResponse['razorpay_signature']?.toString() ?? '',
          ),
        );
      }
    },
    'modal': {
      'ondismiss': () {
        if (!completer.isCompleted) {
          completer.completeError(StateError('Payment was cancelled.'));
        }
      },
    },
  });

  js.JsObject(razorpay, [options]).callMethod('open');
  return completer.future;
}

Future<void> _loadCheckoutScript() async {
  if (js.context['Razorpay'] != null) {
    return;
  }
  final existing = html.document.querySelector(
    'script[src="https://checkout.razorpay.com/v1/checkout.js"]',
  );
  if (existing != null) {
    await _waitForRazorpay();
    return;
  }

  final completer = Completer<void>();
  final script = html.ScriptElement()
    ..src = 'https://checkout.razorpay.com/v1/checkout.js'
    ..async = true;
  script.onLoad.first.then((_) => completer.complete());
  script.onError.first.then(
    (_) => completer.completeError(StateError('Failed to load Razorpay.')),
  );
  html.document.head?.append(script);
  await completer.future;
  await _waitForRazorpay();
}

Future<void> _waitForRazorpay() async {
  for (var attempt = 0; attempt < 20; attempt += 1) {
    if (js.context['Razorpay'] != null) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}
