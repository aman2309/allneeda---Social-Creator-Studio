import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/shopping_item.dart';
import '../repositories/shopping_repository.dart';

/// Use case for getting items by category ID
class GetItemsByCategoryId {
  GetItemsByCategoryId(this._repository);

  final ShoppingRepository _repository;

  Future<Either<Failure, List<ShoppingItem>>> call({
    required int categoryId,
    int page = 1,
    int limit = 10,
  }) async {
    return await _repository.getItemsByCategoryId(
      categoryId: categoryId,
      page: page,
      limit: limit,
    );
  }
}

