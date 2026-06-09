/// User login response entity
class UserLoginResponse {
  const UserLoginResponse({
    required this.success,
    this.message,
    this.userId,
    this.exists,
    this.otp,
  });

  final bool success;
  final String? message;
  final String? userId;
  final bool? exists;
  final String? otp;
}

