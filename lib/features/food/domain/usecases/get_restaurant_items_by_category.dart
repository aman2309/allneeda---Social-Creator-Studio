import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/restaurant_item.dart';
import '../repositories/restaurant_item_repository.dart';

/// Use case to get restaurant items by category
class GetRestaurantItemsByCategory {
  GetRestaurantItemsByCategory(this._repository);

  final RestaurantItemRepository _repository;

  Future<Either<Failure, List<RestaurantItem>>> call({
    required int categoryId,
    int page = 1,
    int limit = 10,
    int? rating,
    String? deliveryTime,
    double? unitPrice,
  }) async {
    return await _repository.getRestaurantItemsByCategory(
      categoryId: categoryId,
      page: page,
      limit: limit,
      rating: rating,
      deliveryTime: deliveryTime,
      unitPrice: unitPrice,
    );
  }
}

