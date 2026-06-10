import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/room_join.dart';

/// Repository interface for room joins
abstract class RoomJoinRepository {
  /// Create a room join request
  Future<Either<Failure, RoomJoin>> createRoomJoin({
    required int roomId,
    required int joinBy,
    bool status = true,
  });
}
