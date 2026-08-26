class PaymentMethodModel {
  final String key;
  final String label;
  final String description;

  const PaymentMethodModel({
    required this.key,
    required this.label,
    required this.description,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      key: json["key"] ?? "",
      label: json["label"] ?? "",
      description: json["description"] ?? "",
    );
  }
}
