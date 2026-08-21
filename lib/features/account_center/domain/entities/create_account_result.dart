/// Result of `POST /auth/createAccount`.
class CreateAccountResult {
  const CreateAccountResult({
    required this.userId,
    required this.phoneNo,
    required this.email,
    required this.accountType,
    this.phoneOtp,
    this.emailOtp,
  });

  final int userId;

  /// Masked in production (e.g. "012***895"), full digits are re-sent by the
  /// caller for verification since the UI already has them.
  final String phoneNo;
  final String email;
  final String accountType;

  /// Only echoed back in dev/testing builds.
  final String? phoneOtp;
  final String? emailOtp;
}
