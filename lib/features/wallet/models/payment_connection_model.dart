class PaymentConnectionModel {
  final bool connected;
  final String? identifier;
  final String? method;
  final String? message;

  const PaymentConnectionModel({
    required this.connected,
    this.identifier,
    this.method,
    this.message,
  });

  factory PaymentConnectionModel.fromJson(
      Map<String, dynamic> json,
      ) {
    final dynamic data = json['data'];

    if (data is Map) {
      return PaymentConnectionModel(
        connected: data['connected'] == true ||
            data['isConnected'] == true ||
            json['success'] == true,
        identifier: data['identifier']?.toString(),
        method: data['method']?.toString(),
        message: json['message']?.toString(),
      );
    }

    return PaymentConnectionModel(
      connected: json['success'] == true,
      identifier: json['identifier']?.toString(),
      method: json['method']?.toString(),
      message: json['message']?.toString(),
    );
  }
}