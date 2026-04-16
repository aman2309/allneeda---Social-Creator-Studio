import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/shopping_item.dart';
import '../repositories/shopping_repository.dart';

/// Use case for getting hot deals items
class GetHotDealsItems {
  GetHotDealsItems(this._repository);

  final ShoppingRepository _repository;

  Future<Either<Failure, List<ShoppingItem>>> call({
    int page = 1,
    int limit = 10,
  }) async {
    return await _repository.getHotDealsItems(
      page: page,
      limit: limit,
    );
  }
}

