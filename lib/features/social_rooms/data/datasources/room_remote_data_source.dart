import '../models/create_room_request_model.dart';
import '../models/create_room_response_model.dart';
import '../models/room_response_model.dart';

/// Remote data source contract for rooms
abstract class RoomRemoteDataSource {
  Future<RoomResponseModel> getRoomsByCategoryId({
    required int categoryId,
    int page = 1,
    int limit = 10,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  });
  Future<RoomResponseModel> getRoomsByAuth({
    int page = 1,
    int limit = 10,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  });
  Future<RoomResponseModel> getAllRooms({
    int page = 1,
    int limit = 10,
    String? search,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int? createdBy,
  });
  Future<CreateRoomResponseModel> createRoom(
    CreateRoomRequestModel request,
  );
}
