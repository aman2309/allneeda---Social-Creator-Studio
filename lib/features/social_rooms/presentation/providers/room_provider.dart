import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/room_response_model.dart';
import '../../domain/entities/room.dart';
import '../../domain/repositories/room_repository.dart';
import '../../domain/usecases/create_room.dart';
import '../../domain/usecases/get_all_rooms.dart';
import '../../domain/usecases/get_rooms_by_category_id.dart';

/// Provider for rooms
class RoomProvider extends ChangeNotifier {
  RoomProvider(
    this._getRoomsByCategoryId,
    this._getAllRooms,
    this._createRoom,
  );

  final GetRoomsByCategoryId _getRoomsByCategoryId;
  final GetAllRooms _getAllRooms;
  final CreateRoom _createRoom;

  bool _isLoading = false;
  Failure? _error;
  List<Room> _rooms = [];
  RoomPaginationModel? _pagination;

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<Room> get rooms => _rooms;
  RoomPaginationModel? get pagination => _pagination;

  Future<void> loadRoomsByCategoryId({
    required int categoryId,
    int page = 1,
    int limit = 10,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final params = GetRoomsByCategoryIdParams(
      categoryId: categoryId,
      page: page,
      limit: limit,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );

    final result = await _getRoomsByCategoryId(params);

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (response) {
        _rooms = response.data;
        _pagination = response.pagination;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  Future<void> loadAllRooms({
    int page = 1,
    int limit = 10,
    String? search,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final params = GetAllRoomsParams(
      page: page,
      limit: limit,
      search: search,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );

    final result = await _getAllRooms(params);

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (response) {
        _rooms = response.data;
        _pagination = response.pagination;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Create a new room
  Future<bool> createRoom({
    required int roomCategoriesId,
    required int roomSubCategoriesId,
    required String roomName,
    required String roomType,
    required String title,
    required String description,
    required String coverImage,
    required String url,
    required String emoji,
    bool status = true,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final params = CreateRoomParams(
      roomCategoriesId: roomCategoriesId,
      roomSubCategoriesId: roomSubCategoriesId,
      roomName: roomName,
      roomType: roomType,
      title: title,
      description: description,
      coverImage: coverImage,
      url: url,
      emoji: emoji,
      status: status,
    );

    final result = await _createRoom(params);

    return result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (response) {
        _isLoading = false;
        notifyListeners();
        return response.success;
      },
    );
  }
}
