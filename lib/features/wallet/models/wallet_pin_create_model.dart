class WalletPinCreateModel {
  final bool isPinSet;

  const WalletPinCreateModel({
    required this.isPinSet,
  });

  factory WalletPinCreateModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return WalletPinCreateModel(
      isPinSet: json["isPinSet"] == true,
    );
  }
}