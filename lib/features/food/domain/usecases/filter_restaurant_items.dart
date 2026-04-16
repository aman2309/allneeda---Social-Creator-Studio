import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/restaurant_item.dart';
import '../repositories/restaurant_item_repository.dart';

/// Use case for filtering restaurant items
class FilterRestaurantItems {
  FilterRestaurantItems(this.repository);

  final RestaurantItemRepository repository;

  Future<Either<Failure, List<RestaurantItem>>> call({
    int? minRating,
    int? maxPrice,
    bool? deliveryUnder30,
    String? sortOrder,
    String? itemType,
    int page = 1,
    int limit = 10,
  }) async {
    return await repository.getRestaurantItemsWithFilters(
      minRating: minRating,
      maxPrice: maxPrice,
      deliveryUnder30: deliveryUnder30,
      sortOrder: sortOrder,
      itemType: itemType,
      page: page,
      limit: limit,
    );
  }
}
