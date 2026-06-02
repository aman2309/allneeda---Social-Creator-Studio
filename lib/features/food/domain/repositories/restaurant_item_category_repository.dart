import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/restaurant_item_category.dart';

/// Repository interface for restaurant item categories
abstract class RestaurantItemCategoryRepository {
  /// Get all restaurant item categories with pagination
  Future<Either<Failure, List<RestaurantItemCategory>>> getAllRestaurantItemCategories({
    int page = 1,
    int limit = 20,
  });

  /// Get a single restaurant item category by ID
  Future<Either<Failure, RestaurantItemCategory>> getRestaurantItemCategoryById(
    int categoryId,
  );
}

