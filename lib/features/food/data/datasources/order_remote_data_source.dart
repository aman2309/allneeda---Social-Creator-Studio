import '../../domain/entities/cart_item.dart';
import '../models/order_model.dart';

/// Remote data source for order operations
abstract class OrderRemoteDataSource {
  /// Get orders by authentication
  Future<OrderResponseModel> getOrdersByAuth({
    int page = 1,
    int limit = 10,
  });

  /// Get completed orders
  Future<OrderResponseModel> getCompletedOrders({
    int page = 1,
    int limit = 10,
  });

  /// Get order by ID
  Future<OrderModel> getOrderById(int orderId);

  /// Create a new order
  Future<OrderModel> createOrder({
    required int paymentMethodId,
    required int deliveryAddressId,
    required String orderType,
    required List<CartItem> products,
    int? applyDiscountId,
    String orderTypeString = '',
    String cartType = 'Restaurant',
    int? transactionId,
  });

  /// Process payment for an order
  Future<Map<String, dynamic>> processPayment({
    required int orderId,
    required int paymentMethodId,
    required double amount,
    required String referenceNumber,
    String? metadata,
    String transactionType = 'Order_Now_Payment',
    String status = 'completed',
  });
}
