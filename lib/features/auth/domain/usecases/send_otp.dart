import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/error/failures.dart';
import '../entities/otp_response.dart';
import '../repositories/auth_repository.dart';

/// Use case for sending OTP
class SendOTP {
  SendOTP(this._repository);

  final AuthRepository _repository;

  Future<Either<Failure, OtpResponse>> call(SendOtpParams params) async {
    return _repository.sendOTP(params.phoneNumber);
  }
}

/// Parameters for SendOTP use case
class SendOtpParams extends Equatable {
  const SendOtpParams({
    required this.phoneNumber,
    this.deviceId,
    this.platform,
    this.appVersion,
  });

  final String phoneNumber;
  final String? deviceId;
  final String? platform;
  final String? appVersion;

  @override
  List<Object?> get props => [phoneNumber, deviceId, platform, appVersion];
}

