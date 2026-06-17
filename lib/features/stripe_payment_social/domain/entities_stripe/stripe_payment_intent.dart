/// Stripe payment intent entity
class StripePaymentIntent {
  const StripePaymentIntent({
    required this.success,
    required this.clientSecret,
    required this.paymentIntentId,
    required this.amount,
    required this.currency,
    required this.status,
  });

  final bool success;
  final String clientSecret;
  final String paymentIntentId;
  final double amount;
  final String currency;
  final String status;
}

/// Stripe payment intent response entity
class StripePaymentIntentResponse {
  const StripePaymentIntentResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  final bool success;
  final String message;
  final StripePaymentIntent data;
}

/// Stripe confirm payment intent response entity
class StripeConfirmPaymentIntentResponse {
  const StripeConfirmPaymentIntentResponse({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final Map<String, dynamic>? data;
}

