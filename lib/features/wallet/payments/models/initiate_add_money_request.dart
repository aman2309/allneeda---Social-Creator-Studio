class InitiateAddMoneyRequest {
  final double amount;
  final String method;
  final String currency;

  const InitiateAddMoneyRequest({
    required this.amount,
    required this.method,
    required this.currency,
  });

  Map<String, dynamic> toJson() {
    return {
      "amount": amount,
      "method": method,
      "currency": currency,
    };
  }
}