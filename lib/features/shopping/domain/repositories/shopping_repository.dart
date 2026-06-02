import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/shopping_item.dart';

/// Repository interface for shopping
abstract class ShoppingRepository {
  Future<Either<Failure, List<ShoppingItem>>> getShoppingItems();
  Future<Either<Failure, ShoppingItem>> getShoppingItemById(String id);
  Future<Either<Failure, List<ShoppingItem>>> getShoppingItemsByCategory(String category);
  Future<Either<Failure, List<ShoppingItem>>> getItemsByCategoryId({
    int categoryId,
    int page = 1,
    int limit = 10,
  });
  Future<Either<Failure, List<ShoppingItem>>> getTodayDealsItems({
    int page = 1,
    int limit = 10,
  });
  Future<Either<Failure, List<ShoppingItem>>> getHotDealsItems({
    int page = 1,
    int limit = 10,
  });
}

