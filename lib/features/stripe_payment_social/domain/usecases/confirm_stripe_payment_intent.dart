import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities_stripe/stripe_payment_intent.dart';
import '../repositories/stripe_payment_repository.dart';

/// Parameters for confirming a Stripe payment intent
class ConfirmStripePaymentIntentParams {
  const ConfirmStripePaymentIntentParams({
    required this.paymentIntentId,
    required this.paymentMethodId,
  });

  final String paymentIntentId;
  final String paymentMethodId;
}

/// Use case to confirm a Stripe payment intent
class ConfirmStripePaymentIntent {
  ConfirmStripePaymentIntent(this._repository);

  final StripePaymentRepository _repository;

  Future<Either<Failure, StripeConfirmPaymentIntentResponse>> call(
    ConfirmStripePaymentIntentParams params,
  ) async {
    return await _repository.confirmPaymentIntent(
      paymentIntentId: params.paymentIntentId,
      paymentMethodId: params.paymentMethodId,
    );
  }
}

