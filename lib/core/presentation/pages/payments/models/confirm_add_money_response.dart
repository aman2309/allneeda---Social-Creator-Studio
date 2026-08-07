import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/add_money_transaction.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/wallet_balance.dart';

class ConfirmAddMoneyResponse {
  final WalletBalance wallet;
  final AddMoneyTransaction transaction;

  const ConfirmAddMoneyResponse({
    required this.wallet,
    required this.transaction,
  });

  factory ConfirmAddMoneyResponse.fromJson(
      Map<String, dynamic> json) {
    return ConfirmAddMoneyResponse(
      wallet: WalletBalance.fromJson(
        json["wallet"],
      ),
      transaction: AddMoneyTransaction.fromJson(
        json["transaction"],
      ),
    );
  }
}