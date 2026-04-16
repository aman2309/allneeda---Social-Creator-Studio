import '../models/cart_item_model.dart';
import '../models/cart_model.dart';

/// Remote data source interface for cart operations
abstract class CartRemoteDataSource {
  /// Get cart items by authentication
  Future<CartResponseModel> getCartItems({
    int page = 1,
    int limit = 10,
  });

  /// Add items to cart
  Future<CartModel> addToCart({
    required List<CartItemModel> products,
    required String serviceId,
    bool status = true,
    String? orderType,
    String? cartType,
  });

  /// Update cart
  Future<CartModel> updateCart({
    required int cartId,
    required List<CartItemModel> products,
    required String serviceId,
    bool status = true,
    String? orderType,
    String? cartType,
    int? applyDiscountId,
  });

  /// Delete cart
  Future<void> deleteCart(int cartId);
}

