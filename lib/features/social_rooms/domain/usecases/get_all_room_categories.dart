import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/room_category_response_model.dart';
import '../repositories/room_category_repository.dart';

/// Use case for getting all room categories
class GetAllRoomCategories {
  const GetAllRoomCategories(this._repository);

  final RoomCategoryRepository _repository;

  Future<Either<Failure, RoomCategoryResponseModel>> call(
    GetAllRoomCategoriesParams params,
  ) {
    return _repository.getAllRoomCategories(params);
  }
}
