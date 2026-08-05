class WalletTransactionModel {
  final String id;
  final int userId;

  /// credit / debit
  final String type;

  /// add_money / send_money / withdraw / request / etc.
  final String category;
  final double amount;
  final String currency;
  final String method;
  final String status;
  final String description;
  final String reference;
  final int? counterpartyUserId;
  final double? balanceAfter;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int walletTransactionId;

  const WalletTransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.category,
    required this.amount,
    required this.currency,
    required this.method,
    required this.status,
    required this.description,
    required this.reference,
    this.counterpartyUserId,
    this.balanceAfter,
    required this.createdAt,
    required this.updatedAt,
    required this.walletTransactionId,
  });

  factory WalletTransactionModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return WalletTransactionModel(
      id: json["_id"] ?? "",

      userId: json["user_id"] ?? 0,

      type: json["type"] ?? "",

      category: json["category"] ?? "",

      amount: (json["amount"] ?? 0).toDouble(),

      currency: json["currency"] ?? "",

      method: json["method"] ?? "",

      status: json["status"] ?? "",

      description: json["description"] ?? "",

      reference: json["reference"] ?? "",

      counterpartyUserId: json["counterparty_user_id"],

      balanceAfter: json["balanceAfter"] == null
          ? null
          : (json["balanceAfter"] as num).toDouble(),

      createdAt: DateTime.parse(
        json["created_at"],
      ),

      updatedAt: DateTime.parse(
        json["updated_at"],
      ),

      walletTransactionId:
      json["walletTransaction_id"] ?? 0,
    );
  }

  bool get isCredit => type == "credit";

  bool get isDebit => type == "debit";

  String get formattedAmount {
    final sign = isCredit ? "+" : "-";
    return "$sign \$${amount.toStringAsFixed(2)}";
  }
}