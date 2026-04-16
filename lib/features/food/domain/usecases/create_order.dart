import 'package:dartz/dartz.dart' hide Order;

import '../../../../core/error/failures.dart';
import '../entities/cart_item.dart';
import '../entities/order.dart';
import '../repositories/order_repository.dart';

/// Parameters for creating an order
class CreateOrderParams {
  const CreateOrderParams({
    required this.paymentMethodId,
    required this.deliveryAddressId,
    required this.orderType,
    required this.products,
    this.applyDiscountId,
    this.orderTypeString = '', // "Catering" or "normal"
    this.cartType = 'Restaurant', // "Restaurant" or "Grocery"
    this.transactionId,
  });

  final int paymentMethodId;
  final int deliveryAddressId;
  final String orderType;
  final List<CartItem> products; // List of cart items to include in order
  final int? applyDiscountId;
  final String orderTypeString; // "Catering" or "normal"
  final String cartType; // "Restaurant" or "Grocery"
  final int? transactionId; // Optional transaction ID
}

/// Use case to create a new order
class CreateOrder {
  CreateOrder(this._repository);

  final OrderRepository _repository;

  Future<Either<Failure, Order>> call(CreateOrderParams params) async {
    return await _repository.createOrder(
      paymentMethodId: params.paymentMethodId,
      deliveryAddressId: params.deliveryAddressId,
      orderType: params.orderType,
      products: params.products,
      applyDiscountId: params.applyDiscountId,
      orderTypeString: params.orderTypeString,
      cartType: params.cartType,
      transactionId: params.transactionId,
    );
  }
}
