/// Shared shape for responses that hand back a fresh session for an
/// account: `POST /auth/switchAccount` and `POST /auth/verifySignupOtp`.
class AccountAuthSession {
  const AccountAuthSession({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.accountGroupId,
    required this.accountType,
    required this.accessToken,
    required this.refreshToken,
    this.mongoId,
    this.userImage,
  });

  final int userId;
  final String firstName;
  final String lastName;
  final int? accountGroupId;
  final String? accountType;
  final String accessToken;
  final String refreshToken;
  final String? mongoId;
  final String? userImage;
}
