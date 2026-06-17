import '../../domain/entities_stripe/stripe_payment_intent.dart';

/// Remote data source for Stripe payment operations
abstract class StripePaymentRemoteDataSource {
  /// Create a Stripe payment intent
  Future<StripePaymentIntentResponse> createPaymentIntent({
    required double amount,
    required String currency,
    required String customerEmail,
    Map<String, dynamic>? metadata,
  });

  /// Confirm a Stripe payment intent
  Future<StripeConfirmPaymentIntentResponse> confirmPaymentIntent({
    required String paymentIntentId,
    required String paymentMethodId,
  });
}

