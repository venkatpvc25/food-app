import 'package:equatable/equatable.dart';

class GuestCheckoutOtpResponse extends Equatable {
  const GuestCheckoutOtpResponse({
    required this.phone,
    required this.expiresInSeconds,
    this.debugVerificationCode,
  });

  final String phone;
  final int expiresInSeconds;
  final String? debugVerificationCode;

  factory GuestCheckoutOtpResponse.fromJson(Map<String, dynamic> json) {
    return GuestCheckoutOtpResponse(
      phone: json['phone']?.toString() ?? '',
      expiresInSeconds:
          int.tryParse(json['expiresInSeconds']?.toString() ?? '') ?? 0,
      debugVerificationCode: json['debugVerificationCode']?.toString(),
    );
  }

  @override
  List<Object?> get props => [phone, expiresInSeconds, debugVerificationCode];
}
