import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/account_auth_session.dart';
import '../repositories/account_center_repository.dart';

class VerifySignupOtpParams {
  const VerifySignupOtpParams({
    required this.phoneNo,
    required this.email,
    required this.phoneOtp,
    required this.emailOtp,
  });

  final String phoneNo;
  final String email;
  final String phoneOtp;
  final String emailOtp;
}

/// Use case for verifying the phone + email OTP sent after account creation
/// (`POST /auth/verifySignupOtp`).
class VerifySignupOtp {
  VerifySignupOtp(this.repository);

  final AccountCenterRepository repository;

  Future<Either<Failure, AccountAuthSession>> call(
    VerifySignupOtpParams params,
  ) {
    return repository.verifySignupOtp(
      phoneNo: params.phoneNo,
      email: params.email,
      phoneOtp: params.phoneOtp,
      emailOtp: params.emailOtp,
    );
  }
}
