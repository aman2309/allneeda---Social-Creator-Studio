import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../repositories/auth_repository.dart';

/// Use case for verifying forgot password OTP
class ForgotPasswordOtpVerify {
  ForgotPasswordOtpVerify(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, void>> call(ForgotPasswordOtpVerifyParams params) {
    return _repository.forgotPasswordOtpVerify(
      email: params.email,
      otp: params.otp,
    );
  }
}

class ForgotPasswordOtpVerifyParams extends Equatable {
  const ForgotPasswordOtpVerifyParams({
    required this.email,
    required this.otp,
  });

  final String email;
  final String otp;

  @override
  List<Object?> get props => [email, otp];
}
