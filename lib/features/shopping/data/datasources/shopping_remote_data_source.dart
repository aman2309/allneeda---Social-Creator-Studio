import '../models/shopping_item_model.dart';

/// Remote data source interface for shopping
abstract class ShoppingRemoteDataSource {
  Future<List<ShoppingItemModel>> getShoppingItems();
  Future<ShoppingItemModel> getShoppingItemById(String id);
  Future<List<ShoppingItemModel>> getShoppingItemsByCategory(String category);
  Future<List<ShoppingItemModel>> getItemsByCategoryId({
    int categoryId,
    int page = 1,
    int limit = 10,
  });
  Future<List<ShoppingItemModel>> getTodayDealsItems({
    int page = 1,
    int limit = 10,
  });
  Future<List<ShoppingItemModel>> getHotDealsItems({
    int page = 1,
    int limit = 10,
  });
}

