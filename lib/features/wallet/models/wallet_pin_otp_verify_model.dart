class WalletPinOtpVerifyModel {
  final int otpId;
  final bool verified;

  const WalletPinOtpVerifyModel({
    required this.otpId,
    required this.verified,
  });

  factory WalletPinOtpVerifyModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return WalletPinOtpVerifyModel(
      otpId: int.tryParse(
        json["otpId"]?.toString() ?? "",
      ) ??
          0,
      verified: json["verified"] == true,
    );
  }
}