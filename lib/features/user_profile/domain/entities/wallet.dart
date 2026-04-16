/// Wallet entity
class Wallet {
  const Wallet({
    required this.id,
    required this.userId,
    required this.amount,
    required this.holdAmount,
    required this.status,
    required this.walletId,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final int userId;
  final double amount;
  final double holdAmount;
  final bool status;
  final int walletId;
  final int? createdBy;
  final int? updatedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
