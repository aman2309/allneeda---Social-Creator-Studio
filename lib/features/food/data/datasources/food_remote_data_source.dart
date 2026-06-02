import '../models/food_item_model.dart';

/// Remote data source interface for food
abstract class FoodRemoteDataSource {
  Future<List<FoodItemModel>> getFoodItems();
  Future<FoodItemModel> getFoodItemById(String id);
  Future<List<FoodItemModel>> getFoodItemsByCategory(String category);
}

