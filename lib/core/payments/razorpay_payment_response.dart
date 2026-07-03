import 'package:equatable/equatable.dart';

class RazorpayPaymentResponse extends Equatable {
  const RazorpayPaymentResponse({
    required this.razorpayOrderId,
    required this.razorpayPaymentId,
    required this.razorpaySignature,
  });

  final String razorpayOrderId;
  final String razorpayPaymentId;
  final String razorpaySignature;

  @override
  List<Object?> get props => [
    razorpayOrderId,
    razorpayPaymentId,
    razorpaySignature,
  ];
}
