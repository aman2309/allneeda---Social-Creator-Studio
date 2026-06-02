import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/food_item.dart';
import '../../domain/repositories/food_repository.dart';
import '../datasources/food_remote_data_source.dart';
import '../datasources/food_local_data_source.dart';

/// Food repository implementation
class FoodRepositoryImpl implements FoodRepository {
  FoodRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  final FoodRemoteDataSource remoteDataSource;
  final FoodLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<FoodItem>>> getFoodItems() async {
    if (await networkInfo.isConnected) {
      try {
        final items = await remoteDataSource.getFoodItems();
        await localDataSource.cacheFoodItems(items);
        return Right(items);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      try {
        final cachedItems = await localDataSource.getCachedFoodItems();
        return Right(cachedItems);
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      } catch (e) {
        return Left(NetworkFailure(message: 'No internet connection and no cached data available'));
      }
    }
  }

  @override
  Future<Either<Failure, FoodItem>> getFoodItemById(String id) async {
    if (await networkInfo.isConnected) {
      try {
        final item = await remoteDataSource.getFoodItemById(id);
        return Right(item);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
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
  Future<Either<Failure, List<FoodItem>>> getFoodItemsByCategory(
    String category,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final items = await remoteDataSource.getFoodItemsByCategory(category);
        return Right(items);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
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

