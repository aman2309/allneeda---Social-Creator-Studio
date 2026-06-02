import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/restaurant_item.dart';
import '../repositories/restaurant_item_repository.dart';

/// Use case to search restaurant items
class SearchRestaurantItems {
  SearchRestaurantItems(this._repository);

  final RestaurantItemRepository _repository;

  Future<Either<Failure, List<RestaurantItem>>> call({
    required String searchQuery,
    int page = 1,
    int limit = 10,
  }) async {
    return await _repository.searchRestaurantItems(
      searchQuery: searchQuery,
      page: page,
      limit: limit,
    );
  }
}

