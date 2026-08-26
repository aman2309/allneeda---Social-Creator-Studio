import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/room_sub_category_response_model.dart';
import '../repositories/room_sub_category_repository.dart';

/// Use case for getting all room sub categories
class GetAllRoomSubCategories {
  const GetAllRoomSubCategories(this._repository);

  final RoomSubCategoryRepository _repository;

  Future<Either<Failure, RoomSubCategoryResponseModel>> call(
    GetAllRoomSubCategoriesParams params,
  ) {
    return _repository.getAllRoomSubCategories(params);
  }
}
