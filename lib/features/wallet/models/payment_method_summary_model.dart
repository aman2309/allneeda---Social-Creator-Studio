class PaymentMethodSummaryModel {
  final String method;
  final String label;
  final int count;
  final bool connected;
  final String? identifier;

  const PaymentMethodSummaryModel({
    required this.method,
    required this.label,
    this.count = 0,
    this.connected = false,
    this.identifier,
  });

  factory PaymentMethodSummaryModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return PaymentMethodSummaryModel(
      method: json['method']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      count: json['count'] is int
          ? json['count'] as int
          : int.tryParse(
        json['count']?.toString() ?? '0',
      ) ??
          0,
      connected: json['connected'] == true,
      identifier: json['identifier']?.toString(),
    );
  }
}