import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/otp_response.dart';
import '../entities/update_location_response.dart';
import '../entities/user_login_response.dart';
import '../entities/user_registration_response.dart';
import '../entities/verify_otp_response.dart';

/// Authentication repository interface
abstract class AuthRepository {
  Future<Either<Failure, UserLoginResponse>> checkUserLogin(
    String phoneNo,
    String countryCode,
  );
  Future<Either<Failure, UserLoginResponse>> checkUserEmailLogin(
    String email,
  );
  Future<Either<Failure, VerifyOtpResponse>> loginWithEmail(
    String email,
    String password,
  );
  Future<Either<Failure, OtpResponse>> sendOTP(String phoneNumber);
  Future<Either<Failure, OtpResponse>> resendOTP(
    String phoneNo,
    String countryCode,
    String role,
  );
  Future<Either<Failure, VerifyOtpResponse>> verifyOTP(
      String phoneNo,
      String countryCode,
      String otp, {
        String? email,
        String role = 'User',
        List<String> hobby = const [],
      });
  Future<Either<Failure, UserRegistrationResponse>> createUser({
    required String firstName,
    required String lastName,
    required String phoneNo,
    required String countryCode,
    required String dob,
    required bool isAgreeTermsConditions,
    required String password,
    String? email,
    required int roleId,
    required bool status,
    String? userImage,
    List<String> hobby = const [],
  });
  Future<Either<Failure, UpdateLocationResponse>> updateLocation(
      List<double> coordinates,
      );

  /// Send OTP to initiate forgot password flow
  Future<Either<Failure, OtpResponse>> forgotPasswordMobileVerify({
    required String email,
  });

  /// Verify OTP in forgot password flow
  Future<Either<Failure, void>> forgotPasswordOtpVerify({
    required String email,
    required String otp,
  });

  /// Set new password after OTP verification
  Future<Either<Failure, void>> forgotPasswordChangePassword({
    required String email,
    required String newPassword,
  });
}
