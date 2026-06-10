/// Request model for promoting a reel
class CreateReelPromoteRequestModel {
  const CreateReelPromoteRequestModel({
    required this.promotionDays,
    required this.promotionAmount,
    this.referenceNumber = '',
    this.metadata = const {},
    this.paymentMethodId = '',
  });

  final int promotionDays;
  final int promotionAmount;
  final String referenceNumber;
  final Map<String, dynamic> metadata;
  final String paymentMethodId;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'promotionDays': promotionDays,
      'promotionAmount': promotionAmount,
      'reference_number': referenceNumber,
      'metadata': metadata,
      'payment_method_id': paymentMethodId,
    };
  }
}
