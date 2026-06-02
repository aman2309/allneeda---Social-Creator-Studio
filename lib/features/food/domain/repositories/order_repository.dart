import 'package:dartz/dartz.dart' hide Order;
import '../../../../core/error/failures.dart';
import '../entities/cart_item.dart';
import '../entities/order.dart';

/// Repository interface for order operations
abstract class OrderRepository {
  /// Get orders by authentication
  Future<Either<Failure, List<Order>>> getOrdersByAuth({
    int page = 1,
    int limit = 10,
  });

  /// Get completed orders
  Future<Either<Failure, List<Order>>> getCompletedOrders({
    int page = 1,
    int limit = 10,
  });

  /// Create a new order
  Future<Either<Failure, Order>> createOrder({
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
  Future<Either<Failure, Map<String, dynamic>>> processPayment({
    required int orderId,
    required int paymentMethodId,
    required double amount,
    required String referenceNumber,
    String? metadata,
    String transactionType = 'Order_Now_Payment',
    String status = 'completed',
  });
}
