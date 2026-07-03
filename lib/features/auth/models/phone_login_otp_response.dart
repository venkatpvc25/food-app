import 'package:equatable/equatable.dart';

class PhoneLoginOtpResponse extends Equatable {
  const PhoneLoginOtpResponse({
    required this.phone,
    required this.ttlSeconds,
    this.debugCode,
  });

  final String phone;
  final int ttlSeconds;
  final String? debugCode;

  factory PhoneLoginOtpResponse.fromJson(Map<String, dynamic> json) {
    return PhoneLoginOtpResponse(
      phone: json['phone']?.toString() ?? '',
      ttlSeconds:
          int.tryParse(
            (json['ttlSeconds'] ?? json['expiresInSeconds'])?.toString() ?? '',
          ) ??
          0,
      debugCode: (json['debugCode'] ?? json['debugVerificationCode'])
          ?.toString(),
    );
  }

  @override
  List<Object?> get props => [phone, ttlSeconds, debugCode];
}
