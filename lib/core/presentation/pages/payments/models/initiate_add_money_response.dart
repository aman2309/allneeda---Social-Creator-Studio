import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/add_money_transaction.dart';

class InitiateAddMoneyResponse {
  final AddMoneyTransaction transaction;
  final String? clientSecret;

  const InitiateAddMoneyResponse({
    required this.transaction,
    this.clientSecret,
  });

  factory InitiateAddMoneyResponse.fromJson(
      Map<String, dynamic> json) {
    return InitiateAddMoneyResponse(
      transaction: AddMoneyTransaction.fromJson(
        json["transaction"],
      ),
      clientSecret: json["clientSecret"],
    );
  }
}