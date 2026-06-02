import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/cart.dart';
import '../entities/cart_item.dart';
import '../repositories/cart_repository.dart';

/// Use case to update cart
class UpdateCart {
  UpdateCart(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, Cart>> call({
    required int cartId,
    required List<CartItem> products,
    required String serviceId,
    bool status = true,
    String? orderType,
    String? cartType,
    int? applyDiscountId,
  }) async {
    return await _repository.updateCart(
      cartId: cartId,
      products: products,
      serviceId: serviceId,
      status: status,
      orderType: orderType,
      cartType: cartType,
      applyDiscountId: applyDiscountId,
    );
  }
}
