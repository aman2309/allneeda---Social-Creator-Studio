import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/grocery_category.dart';

/// Repository interface for grocery categories
abstract class GroceryCategoryRepository {
  Future<Either<Failure, List<GroceryCategory>>> getGroceryCategories({
    int page = 1,
    int limit = 10,
  });
}

