import '../../domain/entities/verify_otp_response.dart';

/// Verify OTP response model
// class VerifyOtpResponseModel extends VerifyOtpResponse {
//   const VerifyOtpResponseModel({
//     required super.success,
//     super.message,
//     super.token,
//     super.refreshToken,
//     super.userId,
//   });
//
//   factory VerifyOtpResponseModel.fromJson(Map<String, dynamic> json) {
//     // Extract tokens from data object if present
//     String? accessToken;
//     String? refreshToken;
//     String? userId;
//
//     if (json['data'] is Map<String, dynamic>) {
//       final data = json['data'] as Map<String, dynamic>;
//       accessToken = data['accessToken'] as String?;
//       refreshToken = data['refreshToken'] as String?;
//
//       // Extract user ID from user object if present
//       if (data['user'] is Map<String, dynamic>) {
//         final user = data['user'] as Map<String, dynamic>;
//         userId = user['_id'] as String? ??
//             user['user_id']?.toString() ??
//             user['id'] as String?;
//       }
//     }
//
//     // Fallback to top-level fields if data object doesn't have them
//     accessToken ??= json['token'] as String? ?? json['accessToken'] as String?;
//     refreshToken ??=
//         json['refreshToken'] as String? ?? json['refresh_token'] as String?;
//     userId ??= json['userId'] as String? ?? json['user_id'] as String?;
//
//     return VerifyOtpResponseModel(
//       success: json['success'] as bool? ?? false,
//       message: json['message'] as String?,
//       token: accessToken,
//       refreshToken: refreshToken,
//       userId: userId,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'success': success,
//       if (message != null) 'message': message,
//       if (token != null) 'token': token,
//       if (refreshToken != null) 'refreshToken': refreshToken,
//       if (userId != null) 'userId': userId,
//     };
//   }
// }

/// Verify OTP response model
// class VerifyOtpResponseModel extends VerifyOtpResponse {
//   const VerifyOtpResponseModel({
//     required super.success,
//     super.message,
//     super.token,
//     super.refreshToken,
//     super.userId,
//   });
//
//   factory VerifyOtpResponseModel.fromJson(Map<String, dynamic> json) {
//     // Extract tokens from data object if present
//     String? accessToken;
//     String? refreshToken;
//     String? userId;
//
//     if (json['data'] is Map<String, dynamic>) {
//       final data = json['data'] as Map<String, dynamic>;
//       accessToken = data['accessToken'] as String?;
//       refreshToken = data['refreshToken'] as String?;
//
//       // Extract user ID from user object if present
//       if (data['user'] is Map<String, dynamic>) {
//         final user = data['user'] as Map<String, dynamic>;
//         // Prefer numeric user_id first
//         userId = user['user_id']?.toString() ??
//             user['_id'] as String? ??
//             user['id'] as String?;
//       }
//     }
//
//     // Fallback to top-level fields if data object doesn't have them
//     accessToken ??= json['token'] as String? ?? json['accessToken'] as String?;
//     refreshToken ??=
//         json['refreshToken'] as String? ?? json['refresh_token'] as String?;
//
//     userId ??= json['userId'] as String? ?? json['user_id']?.toString();
//
//     return VerifyOtpResponseModel(
//       success: json['success'] as bool? ?? false,
//       message: json['message'] as String?,
//       token: accessToken,
//       refreshToken: refreshToken,
//       userId: userId,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'success': success,
//       if (message != null) 'message': message,
//       if (token != null) 'token': token,
//       if (refreshToken != null) 'refreshToken': refreshToken,
//       if (userId != null) 'userId': userId,
//     };
//   }
// }

class VerifyOtpResponseModel extends VerifyOtpResponse {
  const VerifyOtpResponseModel({
    required super.success,
    super.message,
    super.token,
    super.refreshToken,
    super.userId,
    super.mongoId, // ✅ NEW
  });

  factory VerifyOtpResponseModel.fromJson(Map<String, dynamic> json) {
    String? accessToken;
    String? refreshToken;
    String? userId;
    String? mongoId;

    if (json['data'] is Map<String, dynamic>) {
      final data = json['data'] as Map<String, dynamic>;

      accessToken = data['accessToken'] as String?;
      refreshToken = data['refreshToken'] as String?;

      if (data['user'] is Map<String, dynamic>) {
        final user = data['user'] as Map<String, dynamic>;

        // ✅ BOTH IDS EXTRACT
        userId = user['user_id']?.toString();
        mongoId = user['_id'] as String?;

        // fallback safety
        userId ??= user['id']?.toString();
      }
    }

    accessToken ??= json['token'] as String? ?? json['accessToken'] as String?;
    refreshToken ??=
        json['refreshToken'] as String? ?? json['refresh_token'] as String?;

    userId ??= json['userId'] as String? ?? json['user_id']?.toString();
    mongoId ??= json['_id'] as String?;

    return VerifyOtpResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      token: accessToken,
      refreshToken: refreshToken,
      userId: userId,
      mongoId: mongoId, // ✅ IMPORTANT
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
    };
  }
}