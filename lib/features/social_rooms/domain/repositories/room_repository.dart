import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/create_room_request_model.dart';
import '../../data/models/create_room_response_model.dart';
import '../../data/models/room_response_model.dart';

/// Parameters required to get rooms by category ID
class GetRoomsByCategoryIdParams {
  const GetRoomsByCategoryIdParams({
    required this.categoryId,
    this.page = 1,
    this.limit = 10,
    this.status = true,
    this.sortBy = 'created_at',
    this.sortOrder = 'desc',
  });

  final int categoryId;
  final int page;
  final int limit;
  final bool status;
  final String sortBy;
  final String sortOrder;
}

/// Parameters required to get rooms by auth
class GetRoomsByAuthParams {
  const GetRoomsByAuthParams({
    this.page = 1,
    this.limit = 10,
    this.status = true,
    this.sortBy = 'created_at',
    this.sortOrder = 'desc',
  });

  final int page;
  final int limit;
  final bool status;
  final String sortBy;
  final String sortOrder;
}

/// Parameters required to get all rooms
class GetAllRoomsParams {
  const GetAllRoomsParams({
    this.page = 1,
    this.limit = 10,
    this.search,
    this.status = true,
    this.sortBy = 'created_at',
    this.sortOrder = 'desc',
    this.createdBy,
  });

  final int page;
  final int limit;
  final String? search;
  final bool status;
  final String sortBy;
  final String sortOrder;

  /// Filter rooms by creator userId (for viewing another user's profile)
  final int? createdBy;
}

/// Repository contract for rooms
abstract class RoomRepository {
  Future<Either<Failure, RoomResponseModel>> getRoomsByCategoryId(
    GetRoomsByCategoryIdParams params,
  );
  Future<Either<Failure, RoomResponseModel>> getRoomsByAuth(
    GetRoomsByAuthParams params,
  );
  Future<Either<Failure, RoomResponseModel>> getAllRooms(
    GetAllRoomsParams params,
  );
  Future<Either<Failure, CreateRoomResponseModel>> createRoom(
    CreateRoomRequestModel request,
  );
}
