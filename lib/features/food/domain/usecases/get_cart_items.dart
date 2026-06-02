import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/cart.dart';
import '../repositories/cart_repository.dart';

/// Use case for getting cart items
class GetCartItems {
  GetCartItems(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, List<Cart>>> call(GetCartItemsParams params) async {
    return await _repository.getCartItems(
      page: params.page,
      limit: params.limit,
    );
  }
}

/// Parameters for GetCartItems use case
class GetCartItemsParams {
  const GetCartItemsParams({
    this.page = 1,
    this.limit = 10,
  });

  final int page;
  final int limit;
}
