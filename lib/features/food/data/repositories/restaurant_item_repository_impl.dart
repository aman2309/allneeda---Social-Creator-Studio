import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/restaurant_item.dart';
import '../../domain/repositories/restaurant_item_repository.dart';
import '../datasources/restaurant_item_remote_data_source.dart';

/// Restaurant item repository implementation
class RestaurantItemRepositoryImpl implements RestaurantItemRepository {
  RestaurantItemRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final RestaurantItemRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<RestaurantItem>>> getRestaurantItemsByCategory({
    required int categoryId,
    int page = 1,
    int limit = 10,
    int? rating,
    String? deliveryTime,
    double? unitPrice,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final items = await remoteDataSource.getRestaurantItemsByCategory(
          categoryId: categoryId,
          page: page,
          limit: limit,
          rating: rating,
          deliveryTime: deliveryTime,
          unitPrice: unitPrice,
        );
        return Right(items);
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
  Future<Either<Failure, List<RestaurantItem>>> searchRestaurantItems({
    required String searchQuery,
    int page = 1,
    int limit = 10,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final items = await remoteDataSource.searchRestaurantItems(
          searchQuery: searchQuery,
          page: page,
          limit: limit,
        );
        return Right(items);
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
  Future<Either<Failure, List<RestaurantItem>>> getRestaurantItemsWithFilters({
    int? minRating,
    int? maxPrice,
    bool? deliveryUnder30,
    String? sortOrder,
    String? itemType,
    int page = 1,
    int limit = 10,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final items = await remoteDataSource.getRestaurantItemsWithFilters(
          minRating: minRating,
          maxPrice: maxPrice,
          deliveryUnder30: deliveryUnder30,
          sortOrder: sortOrder,
          itemType: itemType,
          page: page,
          limit: limit,
        );
        return Right(items);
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

