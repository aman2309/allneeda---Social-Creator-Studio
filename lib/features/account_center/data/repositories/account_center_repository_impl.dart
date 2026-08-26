import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/account_auth_session.dart';
import '../../domain/entities/account_center_data.dart';
import '../../domain/entities/create_account_result.dart';
import '../../domain/repositories/account_center_repository.dart';
import '../datasources/account_center_remote_data_source.dart';

/// Account Center repository implementation.
class AccountCenterRepositoryImpl implements AccountCenterRepository {
  AccountCenterRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final AccountCenterRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, AccountCenterData>> getAccountCenter() async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.getAccountCenter();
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
  Future<Either<Failure, AccountAuthSession>> switchAccount(int userId) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.switchAccount(userId);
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
  Future<Either<Failure, CreateAccountResult>> createAccount({
    required String accountType,
    required String firstName,
    required String lastName,
    required String phoneNo,
    required String email,
    required String dob,
    String? referralCode,
    required bool isAgreeTermsConditions,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.createAccount(
          accountType: accountType,
          firstName: firstName,
          lastName: lastName,
          phoneNo: phoneNo,
          email: email,
          dob: dob,
          referralCode: referralCode,
          isAgreeTermsConditions: isAgreeTermsConditions,
        );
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
  Future<Either<Failure, AccountAuthSession>> verifySignupOtp({
    required String phoneNo,
    required String email,
    required String phoneOtp,
    required String emailOtp,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.verifySignupOtp(
          phoneNo: phoneNo,
          email: email,
          phoneOtp: phoneOtp,
          emailOtp: emailOtp,
        );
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
  Future<Either<Failure, Unit>> updateInterests(List<String> interests) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.updateInterests(interests);
        return const Right(unit);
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
  Future<Either<Failure, Unit>> skipInterests() async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.skipInterests();
        return const Right(unit);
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
