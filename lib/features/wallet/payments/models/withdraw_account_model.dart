class WithdrawAccountModel {
  final int id;
  final String method;
  final String label;
  final String maskedNumber;
  final String? brand;
  final bool isDefault;

  WithdrawAccountModel({
    required this.id,
    required this.method,
    required this.label,
    required this.maskedNumber,
    this.brand,
    required this.isDefault,
  });

  factory WithdrawAccountModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return WithdrawAccountModel(
      id: json["id"] ?? 0,
      method: json["method"] ?? "",
      label: json["label"] ?? "",
      maskedNumber: json["maskedNumber"] ?? "",
      brand: json["brand"],
      isDefault: json["isDefault"] ?? false,
    );
  }
}