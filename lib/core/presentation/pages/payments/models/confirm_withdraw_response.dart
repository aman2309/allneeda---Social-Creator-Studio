import 'package:mr_amani_customer_app/core/presentation/pages/payments/models/wallet_balance.dart';

import 'initiate_withdraw_response.dart';
import 'withdraw_account_model.dart';

class ConfirmWithdrawResponse {
  final WalletBalance wallet;
  final WithdrawTransaction transaction;
  final WithdrawAccountModel receivingAccount;

  ConfirmWithdrawResponse({
    required this.wallet,
    required this.transaction,
    required this.receivingAccount,
  });

  factory ConfirmWithdrawResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return ConfirmWithdrawResponse(
      wallet: WalletBalance.fromJson(
        json["wallet"],
      ),
      transaction: WithdrawTransaction.fromJson(
        json["transaction"],
      ),
      receivingAccount: WithdrawAccountModel.fromJson(
        json["receivingAccount"],
      ),
    );
  }
}