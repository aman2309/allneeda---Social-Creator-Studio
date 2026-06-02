import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/item_category.dart';
import '../../domain/repositories/item_category_repository.dart';
import '../datasources/item_category_remote_data_source.dart';

/// Item category repository implementation
class ItemCategoryRepositoryImpl implements ItemCategoryRepository {
  ItemCategoryRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final ItemCategoryRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<ItemCategory>>> getAllItemCategories({
    int page = 1,
    int limit = 10,
    bool? status,
    String? sortBy,
    String? sortOrder,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final categories = await remoteDataSource.getAllItemCategories(
          page: page,
          limit: limit,
          status: status,
          sortBy: sortBy,
          sortOrder: sortOrder,
        );
        return Right(categories);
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
}

