class InitiateWithdrawRequest {
  final double amount;
  final String accountId;

  InitiateWithdrawRequest({
    required this.amount,
    required this.accountId,
  });

  Map<String, dynamic> toJson() {
    return {
      "amount": amount,
      "accountId": accountId,
    };
  }
}