import '../../domain/entities/otp_response.dart';
import '../../domain/entities/update_location_response.dart';
import '../../domain/entities/user_login_response.dart';
import '../../domain/entities/user_registration_response.dart';
import '../../domain/entities/verify_otp_response.dart';

/// Remote data source interface for authentication
abstract class AuthRemoteDataSource {
  Future<UserLoginResponse> checkUserLogin(String phoneNo);
  Future<OtpResponse> sendOTP(
    String phoneNumber, {
    String? deviceId,
    String? platform,
    String? appVersion,
  });
  Future<OtpResponse> resendOTP(String phoneNo, String role);
  Future<VerifyOtpResponse> verifyOTP(
    String phoneNo,
    String otp, {
    String role = 'User',
    List<String> hobby = const [],
  });
  Future<UserRegistrationResponse> createUser({
    required String firstName,
    required String lastName,
    required String phoneNo,
    required String dob,
    required bool isAgreeTermsConditions,
    required int roleId,
    required bool status,
    String? userImage,
    List<String> hobby = const [],
  });
  Future<UpdateLocationResponse> updateLocation(List<double> coordinates);
  Future<void> sendTwilioSMS(String to, String body);

  /// Send OTP for account deactivation
  Future<OtpResponse> sendOtpForDeactivate(String phoneNo);

  /// Verify OTP for account deactivation
  Future<void> verifyOTPForDeactivate(String phoneNo, String otp);

  /// Complete deactivation with reason and feedback
  Future<void> deactivateVerify({
    required String howCanWeImprove,
    required String timeFrame,
    required String reason,
  });
}
