import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/grocery_item.dart';
import '../../domain/repositories/grocery_item_repository.dart';
import '../datasources/grocery_item_remote_data_source.dart';

/// Grocery item repository implementation
class GroceryItemRepositoryImpl implements GroceryItemRepository {
  GroceryItemRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final GroceryItemRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<GroceryItem>>> getGroceryItemsByCategory({
    required int categoryId,
    int page = 1,
    int limit = 10,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final items = await remoteDataSource.getGroceryItemsByCategory(
          categoryId: categoryId,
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

