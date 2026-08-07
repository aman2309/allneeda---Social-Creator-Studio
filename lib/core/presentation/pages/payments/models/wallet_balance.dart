class WalletBalance {
  final double balance;
  final String currency;

  const WalletBalance({
    required this.balance,
    required this.currency,
  });

  factory WalletBalance.fromJson(Map<String, dynamic> json) {
    return WalletBalance(
      balance: (json["balance"] as num).toDouble(),
      currency: json["currency"] ?? "",
    );
  }
}