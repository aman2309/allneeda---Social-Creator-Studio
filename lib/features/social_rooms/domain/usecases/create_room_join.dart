import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/room_join.dart';
import '../repositories/room_join_repository.dart';

/// Use case for creating a room join request
class CreateRoomJoin {
  CreateRoomJoin(this._repository);

  final RoomJoinRepository _repository;

  Future<Either<Failure, RoomJoin>> call({
    required int roomId,
    required int joinBy,
    bool status = true,
  }) async {
    return await _repository.createRoomJoin(
      roomId: roomId,
      joinBy: joinBy,
      status: status,
    );
  }
}
