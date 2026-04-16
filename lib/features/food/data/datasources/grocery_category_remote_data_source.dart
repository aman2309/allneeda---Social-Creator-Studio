import '../models/grocery_category_model.dart';

/// Remote data source interface for grocery categories
abstract class GroceryCategoryRemoteDataSource {
  Future<List<GroceryCategoryModel>> getGroceryCategories({
    int page = 1,
    int limit = 10,
  });
}

