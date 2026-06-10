import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/room_category_repository.dart';
import '../datasources/room_category_remote_data_source.dart';
import '../models/room_category_response_model.dart';

/// Repository implementation for room categories
class RoomCategoryRepositoryImpl implements RoomCategoryRepository {
  RoomCategoryRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final RoomCategoryRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, RoomCategoryResponseModel>> getAllRoomCategories(
    GetAllRoomCategoriesParams params,
  ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.getAllRoomCategories(
        page: params.page,
        limit: params.limit,
        search: params.search,
        status: params.status,
        sortBy: params.sortBy,
        sortOrder: params.sortOrder,
        typeOfCategory: params.typeOfCategory,
      );
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, statusCode: e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }
}
