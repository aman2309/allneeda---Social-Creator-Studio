import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../data/models/room_category_response_model.dart';
import '../../domain/entities/room_category.dart';
import '../../domain/entities/room_sub_category.dart';
import '../../domain/repositories/room_category_repository.dart';
import '../../domain/repositories/room_sub_category_repository.dart';
import '../../domain/usecases/get_all_room_categories.dart';
import '../../domain/usecases/get_all_room_sub_categories.dart';

/// Provider for room categories
class RoomCategoryProvider extends ChangeNotifier {
  RoomCategoryProvider(
    this._getAllRoomCategories,
    this._getAllRoomSubCategories,
  );

  final GetAllRoomCategories _getAllRoomCategories;
  final GetAllRoomSubCategories _getAllRoomSubCategories;

  bool _isLoading = false;
  bool _isLoadingSubCategories = false;
  Failure? _error;
  List<RoomCategory> _roomCategories = [];
  List<RoomCategory> _publicCategories = [];
  List<RoomCategory> _privateCategories = [];
  List<RoomSubCategory> _roomSubCategories = [];
  PaginationModel? _pagination;

  bool get isLoading => _isLoading;
  bool get isLoadingSubCategories => _isLoadingSubCategories;
  Failure? get error => _error;
  List<RoomCategory> get roomCategories => _roomCategories;
  List<RoomCategory> get publicCategories => _publicCategories;
  List<RoomCategory> get privateCategories => _privateCategories;
  List<RoomSubCategory> get roomSubCategories => _roomSubCategories;
  PaginationModel? get pagination => _pagination;

  Future<void> loadRoomCategories({
    int page = 1,
    int limit = 10,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final allCategories = <RoomCategory>[];
    _publicCategories = [];
    _privateCategories = [];

    // Load Public categories
    final publicParams = GetAllRoomCategoriesParams(
      page: page,
      limit: limit,
      search: search,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
      typeOfCategory: 'Public',
    );

    final publicResult = await _getAllRoomCategories(publicParams);

    publicResult.fold(
      (failure) {
        // If Public categories fail, we still try Private
        _error = failure;
      },
      (response) {
        _publicCategories = response.data;
        allCategories.addAll(response.data);
        _pagination = response.pagination;
      },
    );

    // Load Private categories
    final privateParams = GetAllRoomCategoriesParams(
      page: page,
      limit: limit,
      search: search,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
      typeOfCategory: 'Private',
    );

    final privateResult = await _getAllRoomCategories(privateParams);

    privateResult.fold(
      (failure) {
        // Only set error if both failed or if Public succeeded but Private failed
        if (_error == null || allCategories.isEmpty) {
          _error = failure;
        }
      },
      (response) {
        _privateCategories = response.data;
        allCategories.addAll(response.data);
        // Use Private pagination if available, otherwise keep Public
        if (_pagination == null || response.pagination.totalItems > 0) {
          _pagination = response.pagination;
        }
      },
    );

    _roomCategories = allCategories;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadRoomSubCategories({
    required int roomCategoriesId,
    int page = 1,
    int limit = 10,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    _isLoadingSubCategories = true;
    _error = null;
    notifyListeners();

    final params = GetAllRoomSubCategoriesParams(
      roomCategoriesId: roomCategoriesId,
      page: page,
      limit: limit,
      search: search,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );

    final result = await _getAllRoomSubCategories(params);

    result.fold(
      (failure) {
        _error = failure;
        _roomSubCategories = [];
        _isLoadingSubCategories = false;
      },
      (response) {
        _roomSubCategories = response.data;
        _pagination = response.pagination;
        _isLoadingSubCategories = false;
      },
    );

    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
