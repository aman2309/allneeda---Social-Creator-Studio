import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/room_response_model.dart';
import '../repositories/room_repository.dart';

/// Use case for getting all rooms
class GetAllRooms {
  const GetAllRooms(this._repository);

  final RoomRepository _repository;

  Future<Either<Failure, RoomResponseModel>> call(
    GetAllRoomsParams params,
  ) {
    return _repository.getAllRooms(params);
  }
}

