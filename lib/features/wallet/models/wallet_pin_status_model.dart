class WalletPinStatusModel {
  final bool isPinSet;

  const WalletPinStatusModel({
    required this.isPinSet,
  });

  factory WalletPinStatusModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return WalletPinStatusModel(
      isPinSet: json["isPinSet"] == true,
    );
  }
}