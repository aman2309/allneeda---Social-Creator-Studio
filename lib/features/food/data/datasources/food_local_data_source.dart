import '../models/food_item_model.dart';

/// Local data source interface for food
abstract class FoodLocalDataSource {
  Future<List<FoodItemModel>> getCachedFoodItems();
  Future<void> cacheFoodItems(List<FoodItemModel> items);
  Future<void> clearCache();
}

