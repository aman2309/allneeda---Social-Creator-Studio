import '../models/room_category_response_model.dart';

/// Remote data source contract for room categories
abstract class RoomCategoryRemoteDataSource {
  Future<RoomCategoryResponseModel> getAllRoomCategories({
    int page = 1,
    int limit = 10,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    String? typeOfCategory,
  });
}
