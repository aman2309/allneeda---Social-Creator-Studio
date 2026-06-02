import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/user_address.dart';
import '../../domain/repositories/user_address_repository.dart';
import '../datasources/user_address_remote_data_source.dart';

/// User address repository implementation
class UserAddressRepositoryImpl implements UserAddressRepository {
  UserAddressRepositoryImpl(
    this._remoteDataSource,
    this._networkInfo,
  );

  final UserAddressRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, List<UserAddress>>> getUserAddressesByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final addresses = await _remoteDataSource.getUserAddressesByAuth(
          page: page,
          limit: limit,
        );
        return Right(addresses);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(const NetworkFailure(
        message: 'No internet connection',
      ));
    }
  }

  @override
  Future<Either<Failure, UserAddress>> createUserAddress(
    Map<String, dynamic> data,
  ) async {
    if (await _networkInfo.isConnected) {
      try {
        final address = await _remoteDataSource.createUserAddress(data);
        return Right(address);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(const NetworkFailure(
        message: 'No internet connection',
      ));
    }
  }

  @override
  Future<Either<Failure, UserAddress>> updateUserAddress({
    required int addressId,
    required Map<String, dynamic> data,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final address = await _remoteDataSource.updateUserAddress(
          addressId: addressId,
          data: data,
        );
        return Right(address);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(const NetworkFailure(
        message: 'No internet connection',
      ));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUserAddress(int addressId) async {
    if (await _networkInfo.isConnected) {
      try {
        await _remoteDataSource.deleteUserAddress(addressId);
        return const Right(null);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(const NetworkFailure(
        message: 'No internet connection',
      ));
    }
  }
}



