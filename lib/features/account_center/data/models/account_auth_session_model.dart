import '../../domain/entities/account_auth_session.dart';

/// Shared shape for responses that hand back a fresh session for an
/// account: `POST /auth/switchAccount` and `POST /auth/verifySignupOtp`.
/// Both return `{ user: {...}, accessToken, refreshToken }`.
class AccountAuthSessionModel extends AccountAuthSession {
  const AccountAuthSessionModel({
    required super.userId,
    required super.firstName,
    required super.lastName,
    required super.accountGroupId,
    required super.accountType,
    required super.accessToken,
    required super.refreshToken,
    super.mongoId,
    super.userImage,
  });

  factory AccountAuthSessionModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>? ?? const {};
    return AccountAuthSessionModel(
      userId: user['user_id'] as int? ?? 0,
      firstName: user['firstName'] as String? ?? '',
      lastName: user['lastName'] as String? ?? '',
      accountGroupId: user['account_group_id'] as int?,
      accountType: user['account_type'] as String?,
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      mongoId: user['_id'] as String?,
      userImage: user['user_image'] as String? ?? user['userImage'] as String?,
    );
  }
}
