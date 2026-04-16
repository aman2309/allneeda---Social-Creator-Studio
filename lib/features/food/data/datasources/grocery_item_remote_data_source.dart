import '../models/grocery_item_model.dart';

/// Remote data source interface for grocery items
abstract class GroceryItemRemoteDataSource {
  Future<List<GroceryItemModel>> getGroceryItemsByCategory({
    required int categoryId,
    int page = 1,
    int limit = 10,
  });
}

