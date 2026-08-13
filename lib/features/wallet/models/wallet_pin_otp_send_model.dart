class WalletPinOtpSendModel {
  final int otpId;
  final String maskedDestination;
  final int expiresInSeconds;
  final String? devCode;

  const WalletPinOtpSendModel({
    required this.otpId,
    required this.maskedDestination,
    required this.expiresInSeconds,
    this.devCode,
  });

  factory WalletPinOtpSendModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return WalletPinOtpSendModel(
      otpId: int.tryParse(
        json["otpId"]?.toString() ?? "",
      ) ??
          0,
      maskedDestination:
      json["maskedDestination"]?.toString() ?? "",
      expiresInSeconds:
      int.tryParse(
        json["expiresInSeconds"]?.toString() ?? "",
      ) ??
          0,
      devCode:
      json["devCode"]?.toString(),
    );
  }
}