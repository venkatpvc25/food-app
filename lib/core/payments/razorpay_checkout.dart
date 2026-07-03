import '../models/app_models.dart';
import 'razorpay_checkout_stub.dart'
    if (dart.library.html) 'razorpay_checkout_web.dart'
    if (dart.library.io) 'razorpay_checkout_mobile.dart';
import 'razorpay_payment_response.dart';

Future<RazorpayPaymentResponse> openRazorpayCheckout({
  required RazorpayCheckoutModel checkout,
  required String name,
  required String description,
}) {
  return openRazorpayCheckoutPlatform(
    checkout: checkout,
    name: name,
    description: description,
  );
}
