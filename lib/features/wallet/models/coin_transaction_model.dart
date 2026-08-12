class CoinTransactionModel {
  final String id;
  final int userId;
  final String type;
  final String category;
  final int coins;
  final String description;
  final String reference;
  final int balanceAfter;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int transactionId;

  const CoinTransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.category,
    required this.coins,
    required this.description,
    required this.reference,
    required this.balanceAfter,
    required this.createdAt,
    required this.updatedAt,
    required this.transactionId,
  });

  factory CoinTransactionModel.fromJson(
      Map<String, dynamic> json) {
    return CoinTransactionModel(
      id: json["_id"] ?? "",
      userId: json["user_id"] ?? 0,
      type: json["type"] ?? "",
      category: json["category"] ?? "",
      coins: json["coins"] ?? 0,
      description: json["description"] ?? "",
      reference: json["reference"] ?? "",
      balanceAfter: json["balanceAfter"] ?? 0,
      createdAt: DateTime.parse(
        json["created_at"],
      ),
      updatedAt: DateTime.parse(
        json["updated_at"],
      ),
      transactionId:
      json["coinTransaction_id"] ?? 0,
    );
  }

  bool get isCredit => type == "credit";

  bool get isDebit => type == "debit";
}