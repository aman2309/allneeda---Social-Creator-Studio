import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/grocery_item.dart';

/// Repository interface for grocery items
abstract class GroceryItemRepository {
  Future<Either<Failure, List<GroceryItem>>> getGroceryItemsByCategory({
    required int categoryId,
    int page = 1,
    int limit = 10,
  });
}

