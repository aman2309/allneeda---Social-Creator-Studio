import '../models/restaurant_item_model.dart';

/// Remote data source interface for restaurant items
abstract class RestaurantItemRemoteDataSource {
  /// Get restaurant items by category ID from remote source
  Future<List<RestaurantItemModel>> getRestaurantItemsByCategory({
    required int categoryId,
    int page = 1,
    int limit = 10,
    int? rating,
    String? deliveryTime,
    double? unitPrice,
  });

  /// Search restaurant items by query string
  Future<List<RestaurantItemModel>> searchRestaurantItems({
    required String searchQuery,
    int page = 1,
    int limit = 10,
  });

  /// Get restaurant items with filters
  Future<List<RestaurantItemModel>> getRestaurantItemsWithFilters({
    int? minRating,
    int? maxPrice,
    bool? deliveryUnder30,
    String? sortOrder,
    String? itemType,
    int page = 1,
    int limit = 10,
  });
}

