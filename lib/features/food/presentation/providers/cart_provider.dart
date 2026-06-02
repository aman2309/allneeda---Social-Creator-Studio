import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/usecases/get_cart_items.dart';
import '../../domain/usecases/update_cart.dart';
import '../../domain/usecases/delete_cart.dart';

/// Provider for cart operations
class CartProvider extends ChangeNotifier {
  CartProvider(
    this._getCartItems,
    this._updateCart,
    this._deleteCart,
  );

  final GetCartItems _getCartItems;
  final UpdateCart _updateCart;
  final DeleteCart _deleteCart;

  bool _isLoading = false;
  Failure? _error;
  List<Cart> _carts = [];
  Pagination? _pagination;

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<Cart> get carts => _carts;
  Pagination? get pagination => _pagination;

  /// Get all cart items for the current cart
  List<CartItem> get allCartItems {
    return _carts.expand((cart) => cart.products).toList();
  }

  /// Calculate total price for all items in the cart
  double get totalPrice {
    return allCartItems.fold<double>(0.0, (sum, item) {
      final itemTotal = (item.price - item.discountPrice) * item.quantity;
      return sum + itemTotal;
    });
  }

  /// Calculate total quantity of all items
  int get totalQuantity {
    return allCartItems.fold<int>(0, (sum, item) => sum + item.quantity);
  }

  /// Load cart items
  Future<void> loadCartItems({
    int page = 1,
    int limit = 10,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getCartItems(
      GetCartItemsParams(page: page, limit: limit),
    );

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (carts) {
        _carts = carts;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  /// Refresh cart items
  Future<void> refreshCartItems() async {
    await loadCartItems();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Update cart item quantity
  Future<void> updateCartItemQuantity({
    required int cartId,
    required String itemId,
    required int newQuantity,
    required String serviceId,
  }) async {
    // Find the cart
    final cart = _carts.firstWhere((c) => c.cartId == cartId);

    // Build list of all products with updated quantities (excluding items with quantity <= 0)
    final updatedProducts = cart.products.map((item) {
      if (item.itemId == itemId) {
        // Update the quantity for the item being modified
        return CartItem(
          itemId: item.itemId,
          size: item.size,
          quantity: newQuantity,
          price: item.price,
          discountPrice: item.discountPrice,
          itemDetails: item.itemDetails,
          isGroceryItem: item.isGroceryItem,
        );
      } else {
        // Keep other items as is
        return item;
      }
    }).where((item) => item.quantity > 0).toList(); // Filter out items with quantity <= 0

    // If no remaining items, don't call API (it requires at least one product)
    // Just update local state
    if (updatedProducts.isEmpty) {
      final index = _carts.indexWhere((c) => c.cartId == cartId);
      if (index != -1) {
        _carts.removeAt(index);
        notifyListeners();
      }
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    // Call UPDATE API with all remaining items
    final result = await _updateCart(
      cartId: cartId,
      products: updatedProducts,
      serviceId: serviceId,
      status: cart.status,
      orderType: cart.orderType,
      cartType: cart.cartType,
    );

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (updatedCart) {
        // Update the cart in the list with the server response
        final index = _carts.indexWhere((c) => c.cartId == cartId);
        if (index != -1) {
          _carts[index] = updatedCart;
        }
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  /// Delete cart by ID
  Future<void> deleteCartById(int cartId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _deleteCart(cartId);

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (_) {
        // Remove the cart from the list
        _carts.removeWhere((c) => c.cartId == cartId);
        _isLoading = false;
      },
    );

    notifyListeners();
  }
}
