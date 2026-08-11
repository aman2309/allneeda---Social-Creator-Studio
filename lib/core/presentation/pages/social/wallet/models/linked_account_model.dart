class LinkedAccountModel {
  final int id;
  final String method;
  final String label;
  final String accountHolderName;
  final String? bankName;
  final String? brand;
  final String? maskedNumber;
  final String? identifier;
  final bool isDefault;

  const LinkedAccountModel({
    required this.id,
    required this.method,
    required this.label,
    required this.accountHolderName,
    this.bankName,
    this.brand,
    this.maskedNumber,
    this.identifier,
    required this.isDefault,
  });

  factory LinkedAccountModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return LinkedAccountModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(
        json['id']?.toString() ?? '',
      ) ??
          0,

      method:
      json['method']?.toString() ?? '',

      label:
      json['label']?.toString() ?? '',

      accountHolderName:
      json['accountHolderName']?.toString() ?? '',

      bankName:
      json['bankName']?.toString(),

      brand:
      json['brand']?.toString(),

      maskedNumber:
      json['maskedNumber']?.toString(),

      identifier:
      json['identifier']?.toString(),

      isDefault:
      json['isDefault'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'method': method,
      'label': label,
      'accountHolderName': accountHolderName,
      'bankName': bankName,
      'brand': brand,
      'maskedNumber': maskedNumber,
      'identifier': identifier,
      'isDefault': isDefault,
    };
  }

  LinkedAccountModel copyWith({
    int? id,
    String? method,
    String? label,
    String? accountHolderName,
    String? bankName,
    String? brand,
    String? maskedNumber,
    String? identifier,
    bool? isDefault,
  }) {
    return LinkedAccountModel(
      id: id ?? this.id,
      method: method ?? this.method,
      label: label ?? this.label,
      accountHolderName:
      accountHolderName ?? this.accountHolderName,
      bankName: bankName ?? this.bankName,
      brand: brand ?? this.brand,
      maskedNumber:
      maskedNumber ?? this.maskedNumber,
      identifier:
      identifier ?? this.identifier,
      isDefault:
      isDefault ?? this.isDefault,
    );
  }
}