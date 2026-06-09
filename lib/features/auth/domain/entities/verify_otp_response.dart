/// Verify OTP response entity
class VerifyOtpResponse {
  const VerifyOtpResponse({
    required this.success,
    this.message,
    this.token,
    this.refreshToken,
    this.userId,
    this.mongoId, // 👈 ADD THIS
  });

  final bool success;
  final String? message;
  final String? token;
  final String? refreshToken;
  final String? userId;
  final String? mongoId; // 👈 ADD THIS
}

