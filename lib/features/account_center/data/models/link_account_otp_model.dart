/// Response of `POST /auth/linkAccount/sendOtp`.
class LinkAccountOtpModel {
  const LinkAccountOtpModel({this.otp, this.expiresAt});

  /// Only echoed back in dev/testing builds.
  final String? otp;
  final String? expiresAt;

  factory LinkAccountOtpModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    return LinkAccountOtpModel(
      otp: data['otp'] as String?,
      expiresAt: data['expiresAt'] as String?,
    );
  }
}

/// Response of `POST /auth/linkAccount/verify`.
class LinkAccountVerifyResultModel {
  const LinkAccountVerifyResultModel({
    required this.userId,
    required this.firstName,
    required this.accountGroupId,
    required this.accountType,
  });

  final int userId;
  final String firstName;
  final int? accountGroupId;
  final String? accountType;

  factory LinkAccountVerifyResultModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    final user = data['user'] as Map<String, dynamic>? ?? const {};
    return LinkAccountVerifyResultModel(
      userId: user['user_id'] as int? ?? 0,
      firstName: user['firstName'] as String? ?? '',
      accountGroupId: user['account_group_id'] as int?,
      accountType: user['account_type'] as String?,
    );
  }
}
