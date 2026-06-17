import '../../domain/entities_stripe/stripe_payment_intent.dart';

/// Stripe payment intent data model
class StripePaymentIntentModel extends StripePaymentIntent {
  const StripePaymentIntentModel({
    required super.success,
    required super.clientSecret,
    required super.paymentIntentId,
    required super.amount,
    required super.currency,
    required super.status,
  });

  factory StripePaymentIntentModel.fromJson(Map<String, dynamic> json) {
    return StripePaymentIntentModel(
      success: json['success'] as bool? ?? true,
      clientSecret: json['clientSecret'] as String,
      paymentIntentId: json['paymentIntentId'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      status: json['status'] as String,
    );
  }
}

/// Stripe payment intent response model
class StripePaymentIntentResponseModel extends StripePaymentIntentResponse {
  const StripePaymentIntentResponseModel({
    required super.success,
    required super.message,
    required super.data,
  });

  factory StripePaymentIntentResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final dataJson = json['data'] as Map<String, dynamic>;
    return StripePaymentIntentResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: StripePaymentIntentModel.fromJson(dataJson),
    );
  }
}

/// Stripe confirm payment intent response model
class StripeConfirmPaymentIntentResponseModel
    extends StripeConfirmPaymentIntentResponse {
  const StripeConfirmPaymentIntentResponseModel({
    required super.success,
    required super.message,
    super.data,
  });

  factory StripeConfirmPaymentIntentResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return StripeConfirmPaymentIntentResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] as Map<String, dynamic>?,
    );
  }
}

