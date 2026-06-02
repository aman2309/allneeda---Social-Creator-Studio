import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/restaurant_item.dart';

/// Repository interface for restaurant items
abstract class RestaurantItemRepository {
  /// Get restaurant items by category ID with pagination
  Future<Either<Failure, List<RestaurantItem>>> getRestaurantItemsByCategory({
    required int categoryId,
    int page = 1,
    int limit = 10,
    int? rating,
    String? deliveryTime,
    double? unitPrice,
  });

  /// Search restaurant items by query string
  Future<Either<Failure, List<RestaurantItem>>> searchRestaurantItems({
    required String searchQuery,
    int page = 1,
    int limit = 10,
  });

  /// Get restaurant items with filters
  Future<Either<Failure, List<RestaurantItem>>> getRestaurantItemsWithFilters({
    int? minRating,
    int? maxPrice,
    bool? deliveryUnder30,
    String? sortOrder,
    String? itemType,
    int page = 1,
    int limit = 10,
  });
}

