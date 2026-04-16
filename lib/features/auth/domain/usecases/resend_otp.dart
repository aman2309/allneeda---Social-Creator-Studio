import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../entities/otp_response.dart';
import '../repositories/auth_repository.dart';

/// Use case for resending OTP
class ResendOTP {
  ResendOTP(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, OtpResponse>> call(ResendOtpParams params) async {
    return _repository.resendOTP(params.phoneNo, params.role);
  }
}

/// Parameters for ResendOTP use case
class ResendOtpParams extends Equatable {
  const ResendOtpParams({
    required this.phoneNo,
    this.role = 'User',
  });

  final String phoneNo;
  final String role;

  @override
  List<Object> get props => [phoneNo, role];
}

