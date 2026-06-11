import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../entities/verify_otp_response.dart';
import '../repositories/auth_repository.dart';

/// Use case for email and password login
class LoginWithEmail {
  LoginWithEmail(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, VerifyOtpResponse>> call(LoginWithEmailParams params) {
    return _repository.loginWithEmail(params.email, params.password);
  }
}

/// Parameters for [LoginWithEmail]
class LoginWithEmailParams extends Equatable {
  const LoginWithEmailParams({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  @override
  List<Object> get props => [email, password];
}
