import '../../domain/entities/otp_response.dart';
import '../../domain/entities/update_location_response.dart';
import '../../domain/entities/user_login_response.dart';
import '../../domain/entities/verify_otp_response.dart';
import '../../domain/entities/user_registration_response.dart';

/// Remote data source interface for authentication
abstract class AuthRemoteDataSource {
  Future<UserLoginResponse> checkUserLogin(String phoneNo, String countryCode);
  Future<UserLoginResponse> checkUserEmailLogin(String email);
  Future<VerifyOtpResponse> loginWithEmail(String email, String password);
  Future<OtpResponse> sendOTP(
      String phoneNumber, {
        String? deviceId,
        String? platform,
        String? appVersion,
      });
  Future<OtpResponse> resendOTP(String phoneNo, String countryCode, String role);
  Future<VerifyOtpResponse> verifyOTP(
      String phoneNo,
      String countryCode,
      String otp, {
        String? email,
        String role = 'User',
        List<String> hobby = const [],
      });
  Future<UserRegistrationResponse> createUser({
    required String firstName,
    required String lastName,
    String? email,
    required String phoneNo,
    required String countryCode,
    required String dob,
    required bool isAgreeTermsConditions,
    required String password,
    required int roleId,
    required bool status,
    String? userImage,
    List<String> hobby = const [],
  });
  Future<UpdateLocationResponse> updateLocation(List<double> coordinates);
  Future<void> sendTwilioSMS(String to, String body);

  /// Load server copy for deactivate-account screen (bullets, messaging).
  Future<Map<String, dynamic>> getDeactivateInfo();

  /// Send OTP for account deactivation
  Future<OtpResponse> sendOtpForDeactivate(String phoneNo, String countryCode);

  /// Verify OTP for account deactivation
  Future<void> verifyOTPForDeactivate(String otp);

  /// Complete deactivation with reason and feedback
  Future<void> deactivateVerify({
    required String howCanWeImprove,
    required String timeFrame,
    required String reason,
  });

  /// Send OTP for forgot password flow
  Future<OtpResponse> forgotPasswordMobileVerify({required String email});

  /// Verify OTP for forgot password flow
  Future<void> forgotPasswordOtpVerify({
    required String email,
    required String otp,
  });

  /// Reset password after OTP verification
  Future<void> forgotPasswordChangePassword({
    required String email,
    required String newPassword,
  });
}
