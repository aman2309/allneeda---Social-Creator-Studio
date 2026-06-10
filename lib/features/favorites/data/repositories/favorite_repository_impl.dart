import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/favorite.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../datasources/favorite_remote_data_source.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  FavoriteRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final FavoriteRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, Favorite>> createFavorite({
    required String itemId,
    required bool status,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.createFavorite(
          itemId: itemId,
          status: status,
        );
        return Right(result);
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
      return const Left(
        NetworkFailure(message: 'No internet connection'),
      );
    }
  }

  @override
  Future<Either<Failure, List<Favorite>>> getFavoritesByAuth({
    int page = 1,
    int limit = 10,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getFavoritesByAuth(
          page: page,
          limit: limit,
        );
        return Right(result);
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
      return const Left(
        NetworkFailure(message: 'No internet connection'),
      );
    }
  }

  @override
  Future<Either<Failure, void>> deleteFavorite(String favoriteId) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteFavorite(favoriteId);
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
      return const Left(
        NetworkFailure(message: 'No internet connection'),
      );
    }
  }
}

