import 'package:equatable/equatable.dart';

class DeliveryCompletionOtpResponse extends Equatable {
  const DeliveryCompletionOtpResponse({
    required this.orderId,
    required this.phone,
    required this.expiresInSeconds,
    this.debugVerificationCode,
  });

  final String orderId;
  final String phone;
  final int expiresInSeconds;
  final String? debugVerificationCode;

  factory DeliveryCompletionOtpResponse.fromJson(Map<String, dynamic> json) {
    return DeliveryCompletionOtpResponse(
      orderId: json['orderId']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      expiresInSeconds:
          int.tryParse(json['expiresInSeconds']?.toString() ?? '') ?? 0,
      debugVerificationCode: json['debugVerificationCode']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
    orderId,
    phone,
    expiresInSeconds,
    debugVerificationCode,
  ];
}
