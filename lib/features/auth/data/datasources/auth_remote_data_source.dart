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
  Future<OtpResponse> resendOTP(
    String phoneNo,
    String countryCode,
    String role,
  );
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

  /// Complete deactivation with reason and feedback. Returns the raw
  /// response body (`success`, `message`, `data.accountStatus`,
  /// `data.reactivateAt`, ...).
  Future<Map<String, dynamic>> deactivateVerify({
    required String howCanWeImprove,
    required String timeFrame,
    required String reason,
  });

  /// Send an OTP to re-confirm identity before deactivating via phone.
  Future<Map<String, dynamic>> sendOtpForDeactivate(
    String phoneNo,
    String countryCode,
  );

  /// Verify the OTP sent by [sendOtpForDeactivate].
  Future<Map<String, dynamic>> verifyOTPForDeactivate(String otp);

  /// Load server copy for the delete-account flow (reasons, upsell modal,
  /// confirm/final screen copy).
  Future<Map<String, dynamic>> getDeleteAccountInfo();

  /// Send a deletion verification code to the account's registered email.
  Future<Map<String, dynamic>> sendDeleteAccountOtp({required String reason});

  /// Verify the deletion code sent to the account's registered email.
  Future<Map<String, dynamic>> verifyDeleteAccountOtp({required String otp});

  /// Confirm deletion — deactivates immediately with a 30-day grace period
  /// before permanent deletion. Returns the raw response body (`message`,
  /// `data.accountStatus`, `data.permanentDeleteAt`, ...).
  Future<Map<String, dynamic>> confirmDeleteAccount();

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
