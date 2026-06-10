import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/room_sub_category_response_model.dart';

/// Parameters required to get all room sub categories
class GetAllRoomSubCategoriesParams {
  const GetAllRoomSubCategoriesParams({
    required this.roomCategoriesId,
    this.page = 1,
    this.limit = 10,
    this.search = '',
    this.status = true,
    this.sortBy = 'created_at',
    this.sortOrder = 'desc',
  });

  final int roomCategoriesId;
  final int page;
  final int limit;
  final String search;
  final bool status;
  final String sortBy;
  final String sortOrder;
}

/// Repository contract for room sub categories
abstract class RoomSubCategoryRepository {
  Future<Either<Failure, RoomSubCategoryResponseModel>> getAllRoomSubCategories(
    GetAllRoomSubCategoriesParams params,
  );
}
