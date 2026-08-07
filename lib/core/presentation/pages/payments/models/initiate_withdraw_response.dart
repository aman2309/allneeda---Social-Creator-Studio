import 'withdraw_account_model.dart';

class InitiateWithdrawResponse {
  final WithdrawTransaction transaction;
  final WithdrawAccountModel receivingAccount;

  InitiateWithdrawResponse({
    required this.transaction,
    required this.receivingAccount,
  });

  factory InitiateWithdrawResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return InitiateWithdrawResponse(
      transaction: WithdrawTransaction.fromJson(
        json["transaction"],
      ),
      receivingAccount: WithdrawAccountModel.fromJson(
        json["receivingAccount"],
      ),
    );
  }
}

class WithdrawTransaction {
  final int walletTransactionId;
  final double amount;
  final String method;
  final String status;
  final String description;
  final String reference;
  final DateTime createdAt;

  WithdrawTransaction({
    required this.walletTransactionId,
    required this.amount,
    required this.method,
    required this.status,
    required this.description,
    required this.reference,
    required this.createdAt,
  });

  factory WithdrawTransaction.fromJson(
      Map<String, dynamic> json,
      ) {
    return WithdrawTransaction(
      walletTransactionId: json["walletTransaction_id"],
      amount: (json["amount"] as num).toDouble(),
      method: json["method"] ?? "",
      status: json["status"] ?? "",
      description: json["description"] ?? "",
      reference: json["reference"] ?? "",
      createdAt: DateTime.parse(
        json["created_at"],
      ),
    );
  }
}