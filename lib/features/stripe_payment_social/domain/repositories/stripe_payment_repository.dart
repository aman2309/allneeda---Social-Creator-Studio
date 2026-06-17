import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities_stripe/stripe_payment_intent.dart';

/// Repository interface for Stripe payment operations
abstract class StripePaymentRepository {
  /// Create a Stripe payment intent
  Future<Either<Failure, StripePaymentIntentResponse>> createPaymentIntent({
    required double amount,
    required String currency,
    required String customerEmail,
    Map<String, dynamic>? metadata,
  });

  /// Confirm a Stripe payment intent
  Future<Either<Failure, StripeConfirmPaymentIntentResponse>>
      confirmPaymentIntent({
    required String paymentIntentId,
    required String paymentMethodId,
  });
}

