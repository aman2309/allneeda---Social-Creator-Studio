import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/room_response_model.dart';
import '../repositories/room_repository.dart';

/// Use case for getting rooms by category ID
class GetRoomsByCategoryId {
  const GetRoomsByCategoryId(this._repository);

  final RoomRepository _repository;

  Future<Either<Failure, RoomResponseModel>> call(
    GetRoomsByCategoryIdParams params,
  ) {
    return _repository.getRoomsByCategoryId(params);
  }
}
