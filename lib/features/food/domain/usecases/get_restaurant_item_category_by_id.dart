import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/restaurant_item_category.dart';
import '../repositories/restaurant_item_category_repository.dart';

/// Use case to get a restaurant item category by ID
class GetRestaurantItemCategoryById {
  GetRestaurantItemCategoryById(this._repository);

  final RestaurantItemCategoryRepository _repository;

  Future<Either<Failure, RestaurantItemCategory>> call(int categoryId) async {
    return await _repository.getRestaurantItemCategoryById(categoryId);
  }
}
