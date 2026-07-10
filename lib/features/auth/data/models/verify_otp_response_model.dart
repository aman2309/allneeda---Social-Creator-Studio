import '../../domain/entities/verify_otp_response.dart';


class VerifyOtpResponseModel extends VerifyOtpResponse {
  const VerifyOtpResponseModel({
    required super.success,
    super.message,
    super.token,
    super.refreshToken,
    super.userId,
    super.mongoId,

    // NEW
    super.firstName,
    super.lastName,
    super.profileImage,
  });

  factory VerifyOtpResponseModel.fromJson(Map<String, dynamic> json) {
    String? accessToken;
    String? refreshToken;
    String? userId;
    String? mongoId;

    // NEW
    String? firstName;
    String? lastName;
    String? profileImage;

    if (json['data'] is Map<String, dynamic>) {
      final data = json['data'] as Map<String, dynamic>;

      accessToken = data['accessToken'] as String?;
      refreshToken = data['refreshToken'] as String?;

      if (data['user'] is Map<String, dynamic>) {
        final user = data['user'] as Map<String, dynamic>;

        // Existing
        userId = user['user_id']?.toString();
        mongoId = user['_id']?.toString();

        userId ??= user['id']?.toString();

        // NEW
        firstName = user['firstName']?.toString();
        lastName = user['lastName']?.toString();
        profileImage = user['user_image']?.toString();
      }
    }

    accessToken ??= json['token'] as String? ?? json['accessToken'] as String?;

    refreshToken ??=
        json['refreshToken'] as String? ??
            json['refresh_token'] as String?;

    userId ??= json['userId']?.toString() ?? json['user_id']?.toString();
    mongoId ??= json['_id']?.toString();

    firstName ??= json['firstName']?.toString();
    lastName ??= json['lastName']?.toString();
    profileImage ??= json['user_image']?.toString();

    return VerifyOtpResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      token: accessToken,
      refreshToken: refreshToken,
      userId: userId,
      mongoId: mongoId,

      // NEW
      firstName: firstName,
      lastName: lastName,
      profileImage: profileImage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (message != null) 'message': message,
      if (token != null) 'token': token,
      if (refreshToken != null) 'refreshToken': refreshToken,
      if (userId != null) 'userId': userId,
      if (mongoId != null) 'mongoId': mongoId,

      // NEW
      if (firstName != null) 'firstName': firstName,
      if (lastName != null) 'lastName': lastName,
      if (profileImage != null) 'user_image': profileImage,
    };
  }
}