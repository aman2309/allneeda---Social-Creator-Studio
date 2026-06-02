import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/item_category.dart';
import '../repositories/item_category_repository.dart';

/// Use case for getting all item categories
class GetAllItemCategories {
  GetAllItemCategories(this._repository);

  final ItemCategoryRepository _repository;

  Future<Either<Failure, List<ItemCategory>>> call({
    int page = 1,
    int limit = 10,
    bool? status,
    String? sortBy,
    String? sortOrder,
  }) async {
    return await _repository.getAllItemCategories(
      page: page,
      limit: limit,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );
  }
}

