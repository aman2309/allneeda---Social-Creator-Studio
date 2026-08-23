import '../../domain/entities/create_account_result.dart';

/// Response of `POST /auth/createAccount`.
class CreateAccountResultModel extends CreateAccountResult {
  const CreateAccountResultModel({
    required super.userId,
    required super.phoneNo,
    required super.email,
    required super.accountType,
    super.phoneOtp,
    super.emailOtp,
  });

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
