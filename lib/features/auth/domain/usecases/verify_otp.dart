import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../entities/verify_otp_response.dart';
import '../repositories/auth_repository.dart';

/// Use case for verifying OTP
class VerifyOTP {
  VerifyOTP(this._repository);

  final AuthRepository _repository;

  // Future<Either<Failure, VerifyOtpResponse>> call(VerifyOtpParams params) async {
  //   return _repository.verifyOTP(
  //     params.phoneNo,
  //     params.otp,
  //     role: params.role,
  //     hobby: params.hobby,
  //   );
  // }
  Future<Either<Failure, VerifyOtpResponse>> call(
      VerifyOtpParams params,
      ) async {
    return _repository.verifyOTP(
      params.phoneNo,
      params.countryCode,
      params.otp,
      role: params.role,
      hobby: params.hobby,
    );
  }
}

/// Parameters for VerifyOTP use case
// class VerifyOtpParams extends Equatable {
//   const VerifyOtpParams({
//     required this.phoneNo,
//     required this.otp,
//     this.role = 'User',
//     this.hobby = const [],
//   });
//
//   final String phoneNo;
//   final String otp;
//   final String role;
//   final List<String> hobby;
//
//   @override
//   List<Object> get props => [phoneNo, otp, role, hobby];
// }

class VerifyOtpParams extends Equatable {
  const VerifyOtpParams({
    required this.phoneNo,
    required this.countryCode,
    required this.otp,
    this.role = 'User',
    this.hobby = const [],
  });

  final String phoneNo;
  final String countryCode;
  final String otp;
  final String role;
  final List<String> hobby;

  @override
  List<Object> get props => [
    phoneNo,
    countryCode,
    otp,
    role,
    hobby,
  ];
}
