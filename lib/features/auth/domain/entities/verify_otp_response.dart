/// Verify OTP response entity
library;

class VerifyOtpResponse {
  const VerifyOtpResponse({
    required this.success,
    this.message,
    this.token,
    this.refreshToken,
    this.userId,
    this.mongoId,

    // User Info
    this.firstName,
    this.lastName,
    this.profileImage,
  });

  final bool success;
  final String? message;
  final String? token;
  final String? refreshToken;
  final String? userId;
  final String? mongoId;

  /// User Info
  final String? firstName;
  final String? lastName;
  final String? profileImage;
}
