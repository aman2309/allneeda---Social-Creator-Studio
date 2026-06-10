/// OTP response entity
class OtpResponse {
  const OtpResponse({
    required this.success,
    this.message,
    this.otp,
  });

  final bool success;
  final String? message;
  final String? otp;
}

