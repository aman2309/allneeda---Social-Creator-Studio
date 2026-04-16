import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/restaurant_item_category.dart';
import '../../domain/repositories/restaurant_item_category_repository.dart';
import '../datasources/restaurant_item_category_remote_data_source.dart';

/// Restaurant item category repository implementation
class RestaurantItemCategoryRepositoryImpl
    implements RestaurantItemCategoryRepository {
  RestaurantItemCategoryRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final RestaurantItemCategoryRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<RestaurantItemCategory>>>
      getAllRestaurantItemCategories({
    int page = 1,
    int limit = 20,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final categories =
            await remoteDataSource.getAllRestaurantItemCategories(
          page: page,
          limit: limit,
        );
        return Right(categories);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(
            ServerFailure(message: e.message, statusCode: e.statusCode));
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
  Future<Either<Failure, RestaurantItemCategory>> getRestaurantItemCategoryById(
    int categoryId,
  ) async {
    if (await networkInfo.isConnected) {
      try {
        final category =
            await remoteDataSource.getRestaurantItemCategoryById(categoryId);
        return Right(category);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(
            ServerFailure(message: e.message, statusCode: e.statusCode));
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

