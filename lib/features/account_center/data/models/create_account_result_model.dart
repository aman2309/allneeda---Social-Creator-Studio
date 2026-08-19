/// Response of `POST /auth/createAccount`.
class CreateAccountResultModel {
  const CreateAccountResultModel({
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

  factory CreateAccountResultModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    return CreateAccountResultModel(
      userId: data['user_id'] as int? ?? 0,
      phoneNo: data['phoneNo'] as String? ?? '',
      email: data['Email'] as String? ?? '',
      accountType: data['accountType'] as String? ?? 'Personal',
      phoneOtp: data['phoneOtp'] as String?,
      emailOtp: data['emailOtp'] as String?,
    );
  }
}
