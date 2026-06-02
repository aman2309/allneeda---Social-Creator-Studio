import '../models/shopping_item_model.dart';

/// Local data source interface for shopping
abstract class ShoppingLocalDataSource {
  Future<List<ShoppingItemModel>> getCachedShoppingItems();
  Future<void> cacheShoppingItems(List<ShoppingItemModel> items);
  Future<void> clearCache();
}

