import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/otp_response.dart';
import '../repositories/auth_repository.dart';

/// Use case for sending forgot password verification code
class ForgotPasswordMobileVerify {
  ForgotPasswordMobileVerify(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, OtpResponse>> call(
    ForgotPasswordMobileVerifyParams params,
  ) {
    return _repository.forgotPasswordMobileVerify(email: params.email);
  }
}

class ForgotPasswordMobileVerifyParams extends Equatable {
  const ForgotPasswordMobileVerifyParams({required this.email});

  final String email;

  @override
  List<Object?> get props => [email];
}
