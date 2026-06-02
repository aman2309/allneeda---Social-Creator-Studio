import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/grocery_item.dart';
import '../repositories/grocery_item_repository.dart';

/// Use case for getting grocery items by category
class GetGroceryItemsByCategory {
  const GetGroceryItemsByCategory(this.repository);

  final GroceryItemRepository repository;

  Future<Either<Failure, List<GroceryItem>>> call({
    required int categoryId,
    int page = 1,
    int limit = 10,
  }) async {
    return await repository.getGroceryItemsByCategory(
      categoryId: categoryId,
      page: page,
      limit: limit,
    );
  }
}

