import '../models/app_models.dart';
import 'razorpay_payment_response.dart';

Future<RazorpayPaymentResponse> openRazorpayCheckoutPlatform({
  required RazorpayCheckoutModel checkout,
  required String name,
  required String description,
}) {
  throw UnsupportedError('Online payment is available in the web app only.');
}
