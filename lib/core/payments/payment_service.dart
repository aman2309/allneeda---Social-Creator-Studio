/// Payment service interface
abstract class PaymentService {
  Future<PaymentResult> processPayment(PaymentRequest request);
  Future<bool> validatePayment(String paymentId);
  Future<RefundResult> refundPayment(String paymentId, double amount);
}

/// Payment request model
class PaymentRequest {
  const PaymentRequest({
    required this.amount,
    required this.currency,
    this.description,
    this.metadata,
  });

  final double amount;
  final String currency;
  final String? description;
  final Map<String, dynamic>? metadata;
}

/// Payment result model
class PaymentResult {
  const PaymentResult({
    required this.success,
    this.paymentId,
    this.errorMessage,
  });

  final bool success;
  final String? paymentId;
  final String? errorMessage;
}

/// Refund result model
class RefundResult {
  const RefundResult({
    required this.success,
    this.refundId,
    this.errorMessage,
  });

  final bool success;
  final String? refundId;
  final String? errorMessage;
}

