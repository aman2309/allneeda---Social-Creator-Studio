import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/otp_response.dart';
import '../../domain/entities/update_location_response.dart';
import '../../domain/entities/user_login_response.dart';
import '../../domain/entities/user_registration_response.dart';
import '../../domain/entities/verify_otp_response.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

/// Authentication repository implementation
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final AuthRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, UserLoginResponse>> checkUserLogin(
      String phoneNo,
      String countryCode,
      ) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.checkUserLogin(
          phoneNo,
          countryCode,
        );
        return Right(response);
      } on ValidationException catch (e) {
        return Left(ValidationFailure(message: e.message, errors: e.errors));
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, UserLoginResponse>> checkUserEmailLogin(
      String email,
      ) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.checkUserEmailLogin(email);
        return Right(response);
      } on ValidationException catch (e) {
        return Left(
          ValidationFailure(
            message: e.message,
            errors: e.errors,
          ),
        );
      } on NotFoundException catch (e) {
        return Left(
          ServerFailure(
            message: e.message,
            statusCode: 404,
          ),
        );
      } on ServerException catch (e) {
        return Left(
          ServerFailure(
            message: e.message,
            statusCode: e.statusCode,
          ),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, VerifyOtpResponse>> loginWithEmail(
    String email,
    String password,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.loginWithEmail(email, password);
        return Right(response);
      } on ValidationException catch (e) {
        return Left(ValidationFailure(message: e.message, errors: e.errors));
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, OtpResponse>> sendOTP(String phoneNumber) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.sendOTP(phoneNumber);
        return Right(response);
      } on ValidationException catch (e) {
        return Left(ValidationFailure(message: e.message, errors: e.errors));
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, OtpResponse>> resendOTP(
      String phoneNo,
      String countryCode,
      String role,
      ) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.resendOTP(
          phoneNo,
          countryCode,
          role,
        );
        return Right(response);
      } on ValidationException catch (e) {
        return Left(ValidationFailure(message: e.message, errors: e.errors));
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, VerifyOtpResponse>> verifyOTP(
      String phoneNo,
      String countryCode,
      String otp, {
        String? email,
        String role = 'User',
        List<String> hobby = const [],
      }) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.verifyOTP(
          phoneNo,
          countryCode,
          otp,
          email:email,
          role: role,
          hobby: hobby,
        );
        return Right(response);
      } on ValidationException catch (e) {
        return Left(ValidationFailure(message: e.message, errors: e.errors));
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, UserRegistrationResponse>> createUser({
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
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.createUser(
          firstName: firstName,
          lastName: lastName,
          email: email,
          phoneNo: phoneNo,
          countryCode: countryCode,
          dob: dob,
          isAgreeTermsConditions: isAgreeTermsConditions,
          password: password,
          roleId: roleId,
          status: status,
          userImage: userImage,
          hobby: hobby,
        );
        return Right(response);
      } on ValidationException catch (e) {
        return Left(ValidationFailure(message: e.message, errors: e.errors));
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, UpdateLocationResponse>> updateLocation(
      List<double> coordinates,
      ) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.updateLocation(coordinates);
        return Right(response);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, OtpResponse>> forgotPasswordMobileVerify({
    required String email,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final response =
            await remoteDataSource.forgotPasswordMobileVerify(email: email);
        return Right(response);
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> forgotPasswordOtpVerify({
    required String email,
    required String otp,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.forgotPasswordOtpVerify(
          email: email,
          otp: otp,
        );
        return const Right(null);
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> forgotPasswordChangePassword({
    required String email,
    required String newPassword,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.forgotPasswordChangePassword(
          email: email,
          newPassword: newPassword,
        );
        return const Right(null);
      } on ServerException catch (e) {
        return Left(
          ServerFailure(message: e.message, statusCode: e.statusCode),
        );
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}
