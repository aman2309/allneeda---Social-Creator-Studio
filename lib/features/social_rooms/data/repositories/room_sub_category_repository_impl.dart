import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/repositories/room_sub_category_repository.dart';
import '../datasources/room_sub_category_remote_data_source.dart';
import '../models/room_sub_category_response_model.dart';

/// Repository implementation for room sub categories
class RoomSubCategoryRepositoryImpl implements RoomSubCategoryRepository {
  RoomSubCategoryRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  final RoomSubCategoryRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, RoomSubCategoryResponseModel>>
      getAllRoomSubCategories(
    GetAllRoomSubCategoriesParams params,
  ) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.getAllRoomSubCategories(
        roomCategoriesId: params.roomCategoriesId,
        page: params.page,
        limit: params.limit,
        search: params.search,
        status: params.status,
        sortBy: params.sortBy,
        sortOrder: params.sortOrder,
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
