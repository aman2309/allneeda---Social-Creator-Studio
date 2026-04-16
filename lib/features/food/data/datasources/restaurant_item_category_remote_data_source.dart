import '../models/restaurant_item_category_model.dart';

/// Remote data source interface for restaurant item categories
abstract class RestaurantItemCategoryRemoteDataSource {
  /// Get all restaurant item categories from remote source
  Future<List<RestaurantItemCategoryModel>> getAllRestaurantItemCategories({
    int page = 1,
    int limit = 20,
  });

  /// Get a single restaurant item category by ID
  Future<RestaurantItemCategoryModel> getRestaurantItemCategoryById(
    int categoryId,
  );
}

