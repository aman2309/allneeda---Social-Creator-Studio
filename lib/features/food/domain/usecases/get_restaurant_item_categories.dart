import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/restaurant_item_category.dart';
import '../repositories/restaurant_item_category_repository.dart';

/// Use case to get all restaurant item categories
class GetRestaurantItemCategories {
  GetRestaurantItemCategories(this._repository);

  final RestaurantItemCategoryRepository _repository;

  Future<Either<Failure, List<RestaurantItemCategory>>> call({
    int page = 1,
    int limit = 20,
  }) async {
    return await _repository.getAllRestaurantItemCategories(
      page: page,
      limit: limit,
    );
  }
}

