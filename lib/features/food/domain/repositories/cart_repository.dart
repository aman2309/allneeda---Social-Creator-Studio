import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/cart.dart';
import '../entities/cart_item.dart';

/// Repository interface for cart operations
abstract class CartRepository {
  /// Get cart items by authentication
  Future<Either<Failure, List<Cart>>> getCartItems({
    int page = 1,
    int limit = 10,
  });

  /// Add items to cart
  Future<Either<Failure, Cart>> addToCart({
    required List<CartItem> products,
    required String serviceId,
    bool status = true,
    String? orderType,
    String? cartType,
  });

  /// Update cart
  Future<Either<Failure, Cart>> updateCart({
    required int cartId,
    required List<CartItem> products,
    required String serviceId,
    bool status = true,
    String? orderType,
    String? cartType,
    int? applyDiscountId,
  });

  /// Delete cart
  Future<Either<Failure, void>> deleteCart(int cartId);
}

