import '../../domain/entities/otp_response.dart';

/// OTP response model
class OtpResponseModel extends OtpResponse {
  const OtpResponseModel({required super.success, super.message, super.otp});

  factory OtpResponseModel.fromJson(Map<String, dynamic> json) {
    // Extract OTP from data object if present (for resend OTP API response)
    // OTP can be a number or string, so convert to string
    String? otp;
    if (json['data'] is Map<String, dynamic>) {
      final data = json['data'] as Map<String, dynamic>;
      if (data['otp'] != null) {
        otp = data['otp'].toString();
      }
    }

    // Fallback to top-level field if data object doesn't have it
    if (otp == null && json['otp'] != null) {
      otp = json['otp'].toString();
    }

    return OtpResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      otp: otp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (message != null) 'message': message,
      if (otp != null) 'otp': otp,
    };
  }
}
