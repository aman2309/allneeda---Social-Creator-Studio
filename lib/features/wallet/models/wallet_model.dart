class WalletModel {
  final int walletId;
  final double balance;
  final double holdAmount;
  final String currency;
  final int coins;

  const WalletModel({
    required this.walletId,
    required this.balance,
    required this.holdAmount,
    required this.currency,
    required this.coins,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      walletId: json['wallet_id'] ?? 0,
      balance: (json['balance'] ?? 0).toDouble(),
      holdAmount: (json['holdAmount'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'USD',
      coins: json['coins'] ?? 0,
    );
  }
}
