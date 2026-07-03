part of '../screens.dart';

class GuestCheckoutOtpScreen extends StatefulWidget {
  const GuestCheckoutOtpScreen({super.key, required this.otp});

  final GuestCheckoutOtpResponse otp;

  @override
  State<GuestCheckoutOtpScreen> createState() => _GuestCheckoutOtpScreenState();
}
