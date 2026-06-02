import 'package:flutter/foundation.dart';
import '../../domain/entities/user_login_response.dart';

/// User login response model
class UserLoginResponseModel extends UserLoginResponse {
  const UserLoginResponseModel({
    required super.success,
    super.message,
    super.userId,
    super.exists,
    super.otp,
  });

  factory UserLoginResponseModel.fromJson(Map<String, dynamic> json) {
    // Extract OTP from data.otp (can be int or string)
    String? otp;
    if (json['data'] is Map<String, dynamic>) {
      final data = json['data'] as Map<String, dynamic>;
      if (data['otp'] != null) {
        otp = data['otp'].toString();
        debugPrint('UserLoginResponseModel: Extracted OTP from data.otp: $otp');
      } else {
        debugPrint('UserLoginResponseModel: data.otp is null');
      }
    } else {
      debugPrint('UserLoginResponseModel: data is not a Map or is null');
    }

    final model = UserLoginResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      userId: json['userId'] as String? ?? json['user_id'] as String?,
      exists: json['exists'] as bool? ?? json['userExists'] as bool?,
      otp: otp,
    );
    debugPrint('UserLoginResponseModel: Final OTP value: ${model.otp}');
    return model;
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (message != null) 'message': message,
      if (userId != null) 'userId': userId,
      if (exists != null) 'exists': exists,
      if (otp != null) 'otp': otp,
    };
  }
}

