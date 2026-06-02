import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/cart.dart';
import '../entities/cart_item.dart';
import '../repositories/cart_repository.dart';

/// Use case to add items to cart
class AddToCart {
  AddToCart(this._repository);

  final CartRepository _repository;

  Future<Either<Failure, Cart>> call({
    required List<CartItem> products,
    required String serviceId,
    bool status = true,
    String? orderType,
    String? cartType,
  }) async {
    return await _repository.addToCart(
      products: products,
      serviceId: serviceId,
      status: status,
      orderType: orderType,
      cartType: cartType,
    );
  }
}

