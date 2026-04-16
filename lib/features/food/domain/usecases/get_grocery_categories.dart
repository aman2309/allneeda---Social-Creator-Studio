import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/grocery_category.dart';
import '../repositories/grocery_category_repository.dart';

/// Use case for getting all grocery categories
class GetGroceryCategories {
  const GetGroceryCategories(this.repository);

  final GroceryCategoryRepository repository;

  Future<Either<Failure, List<GroceryCategory>>> call({
    int page = 1,
    int limit = 10,
  }) async {
    return await repository.getGroceryCategories(page: page, limit: limit);
  }
}

