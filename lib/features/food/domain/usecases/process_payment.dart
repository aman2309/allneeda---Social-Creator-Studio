import 'package:dartz/dartz.dart' hide Order;
import '../../../../core/error/failures.dart';
import '../repositories/order_repository.dart';

/// Parameters for processing payment
class ProcessPaymentParams {
  const ProcessPaymentParams({
    required this.orderId,
    required this.paymentMethodId,
    required this.amount,
    required this.referenceNumber,
    this.metadata,
    this.transactionType = 'Order_Now_Payment',
    this.status = 'completed',
  });

  final int orderId;
  final int paymentMethodId;
  final double amount;
  final String referenceNumber;
  final String? metadata;
  final String transactionType;
  final String status;
}

/// Use case to process payment for an order
class ProcessPayment {
  ProcessPayment(this._repository);

  final OrderRepository _repository;

  Future<Either<Failure, Map<String, dynamic>>> call(
    ProcessPaymentParams params,
  ) async {
    return await _repository.processPayment(
      orderId: params.orderId,
      paymentMethodId: params.paymentMethodId,
      amount: params.amount,
      referenceNumber: params.referenceNumber,
      metadata: params.metadata,
      transactionType: params.transactionType,
      status: params.status,
    );
  }
}
