import '../models/item_category_model.dart';

/// Remote data source interface for item categories
abstract class ItemCategoryRemoteDataSource {
  Future<List<ItemCategoryModel>> getAllItemCategories({
    int page = 1,
    int limit = 10,
    bool? status,
    String? sortBy,
    String? sortOrder,
  });
}

