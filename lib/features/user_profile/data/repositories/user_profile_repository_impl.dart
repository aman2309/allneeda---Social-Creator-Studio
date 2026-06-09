// import 'dart:nativewrappers/_internal/vm/lib/typed_data_patch.dart';

import 'dart:typed_data';
import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../../domain/usecases/update_user_profile.dart';
import '../datasources/user_profile_remote_data_source.dart';
import '../models/user_profile_model.dart';

/// User profile repository implementation
class UserProfileRepositoryImpl implements UserProfileRepository {
  UserProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final UserProfileRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, UserProfileResponse>> getUserProfileById(
    String userId,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final response =
            await remoteDataSource.getUserProfileById(userId);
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
  Future<Either<Failure, UserProfileResponse>> getUserProfileByAuth() async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.getUserProfileByAuth();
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
  Future<Either<Failure, UserProfileResponse>> updateUserProfile(
    UpdateUserProfileParams params,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.updateUserProfile(params);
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
  Future<Either<Failure, Uint8List>> getUserQrCodeImage(int userId) async {
    if (await networkInfo.isConnected) {
      try {
        final qrImage = await remoteDataSource.getUserQrCodeImage(userId);
        return Right(qrImage);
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
  Future<Either<Failure, UsersResponse>> getAllUsersOtherThanFriends({
    int page = 1,
    int limit = 10,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.getAllUsersOtherThanFriends(
          page: page,
          limit: limit,
        );
        return Right(_mapToUsersResponse(response));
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

  /// Map UsersResponseModel to UsersResponse entity
  UsersResponse _mapToUsersResponse(UsersResponseModel model) {
    return UsersResponse(
      success: model.success,
      message: model.message,
      data: model.data.map((e) => e as UserProfile).toList(),
      pagination: Pagination(
        currentPage: model.pagination.currentPage,
        totalPages: model.pagination.totalPages,
        totalItems: model.pagination.totalItems,
        itemsPerPage: model.pagination.itemsPerPage,
        hasNextPage: model.pagination.hasNextPage,
        hasPrevPage: model.pagination.hasPrevPage,
      ),
      timestamp: model.timestamp,
    );
  }
}
