import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/room_category_response_model.dart';

/// Parameters required to get all room categories
class GetAllRoomCategoriesParams {
  const GetAllRoomCategoriesParams({
    this.page = 1,
    this.limit = 10,
    this.search = '',
    this.status = true,
    this.sortBy = 'created_at',
    this.sortOrder = 'desc',
    this.typeOfCategory,
  });

  final int page;
  final int limit;
  final String search;
  final bool status;
  final String sortBy;
  final String sortOrder;
  final String? typeOfCategory;
}

/// Repository contract for room categories
abstract class RoomCategoryRepository {
  Future<Either<Failure, RoomCategoryResponseModel>> getAllRoomCategories(
    GetAllRoomCategoriesParams params,
  );
}
