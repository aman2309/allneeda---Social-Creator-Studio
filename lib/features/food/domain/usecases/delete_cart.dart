import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/cart_repository.dart';

/// Use case to delete cart
class DeleteCart {
  DeleteCart(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, void>> call(int cartId) async {
    return await _repository.deleteCart(cartId);
  }
}
