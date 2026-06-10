/// Payment method entity
class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.paymentMethod,
    required this.emoji,
    required this.status,
    required this.paymentMethodId,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String paymentMethod;
  final String emoji;
  final bool status;
  final int paymentMethodId;
  final int? createdBy;
  final int? updatedBy;
  final String? createdAt;
  final String? updatedAt;
}

