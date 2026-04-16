import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/grocery_category.dart';
import '../../domain/repositories/grocery_category_repository.dart';
import '../datasources/grocery_category_remote_data_source.dart';

/// Grocery category repository implementation
class GroceryCategoryRepositoryImpl implements GroceryCategoryRepository {
  GroceryCategoryRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final GroceryCategoryRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<GroceryCategory>>> getGroceryCategories({
    int page = 1,
    int limit = 10,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final categories = await remoteDataSource.getGroceryCategories(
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
}

