class AddMoneyTransaction {
  final String id;
  final int walletTransactionId;
  final int userId;

  final String type;
  final String category;
  final String currency;
  final String method;
  final String status;
  final String description;

  final double amount;

  final double? balanceAfter;

  final DateTime createdAt;

  const AddMoneyTransaction({
    required this.id,
    required this.walletTransactionId,
    required this.userId,
    required this.type,
    required this.category,
    required this.currency,
    required this.method,
    required this.status,
    required this.description,
    required this.amount,
    required this.balanceAfter,
    required this.createdAt,
  });

  factory AddMoneyTransaction.fromJson(
      Map<String, dynamic> json) {
    return AddMoneyTransaction(
      id: json["_id"] ?? "",
      walletTransactionId:
      json["walletTransaction_id"] ?? 0,
      userId: json["user_id"] ?? 0,
      type: json["type"] ?? "",
      category: json["category"] ?? "",
      currency: json["currency"] ?? "",
      method: json["method"] ?? "",
      status: json["status"] ?? "",
      description: json["description"] ?? "",
      amount: (json["amount"] as num).toDouble(),
      balanceAfter: json["balanceAfter"] == null
          ? null
          : (json["balanceAfter"] as num).toDouble(),
      createdAt: DateTime.parse(json["created_at"]),
    );
  }
}