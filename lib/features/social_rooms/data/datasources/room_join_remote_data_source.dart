import '../models/room_join_model.dart';

/// Remote data source contract for room joins
abstract class RoomJoinRemoteDataSource {
  /// Create a room join request
  Future<RoomJoinModel> createRoomJoin(RoomJoinModel request);
}
