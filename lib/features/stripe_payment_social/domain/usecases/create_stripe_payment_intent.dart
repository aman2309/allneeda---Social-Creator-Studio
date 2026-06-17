import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities_stripe/stripe_payment_intent.dart';
import '../repositories/stripe_payment_repository.dart';

/// Parameters for creating a Stripe payment intent
class CreateStripePaymentIntentParams {
  const CreateStripePaymentIntentParams({
    required this.amount,
    required this.currency,
    required this.customerEmail,
    this.metadata,
  });

  final double amount;
  final String currency;
  final String customerEmail;
  final Map<String, dynamic>? metadata;
}

/// Use case to create a Stripe payment intent
class CreateStripePaymentIntent {
  CreateStripePaymentIntent(this._repository);

  final StripePaymentRepository _repository;

  Future<Either<Failure, StripePaymentIntentResponse>> call(
    CreateStripePaymentIntentParams params,
  ) async {
    return await _repository.createPaymentIntent(
      amount: params.amount,
      currency: params.currency,
      customerEmail: params.customerEmail,
      metadata: params.metadata,
    );
  }
}

