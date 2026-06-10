import '../models/room_sub_category_response_model.dart';

/// Remote data source contract for room sub categories
abstract class RoomSubCategoryRemoteDataSource {
  Future<RoomSubCategoryResponseModel> getAllRoomSubCategories({
    required int roomCategoriesId,
    int page = 1,
    int limit = 10,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  });
}
