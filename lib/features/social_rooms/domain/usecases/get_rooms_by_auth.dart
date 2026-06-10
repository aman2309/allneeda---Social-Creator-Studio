import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/room_response_model.dart';
import '../repositories/room_repository.dart';

/// Use case for getting rooms by authenticated user
class GetRoomsByAuth {
  const GetRoomsByAuth(this._repository);

  final RoomRepository _repository;

  Future<Either<Failure, RoomResponseModel>> call(GetRoomsByAuthParams params) {
    return _repository.getRoomsByAuth(params);
  }
}
