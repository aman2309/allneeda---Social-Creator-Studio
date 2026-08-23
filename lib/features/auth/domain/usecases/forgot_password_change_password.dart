import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../repositories/auth_repository.dart';

/// Use case for resetting password after OTP verification
class ForgotPasswordChangePassword {
  ForgotPasswordChangePassword(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, void>> call(
    ForgotPasswordChangePasswordParams params,
  ) {
    return _repository.forgotPasswordChangePassword(
      email: params.email,
      newPassword: params.newPassword,
    );
  }
}

class ForgotPasswordChangePasswordParams extends Equatable {
  const ForgotPasswordChangePasswordParams({
    required this.email,
    required this.newPassword,
  });

  final String email;
  final String newPassword;

  @override
  List<Object?> get props => [email, newPassword];
}
