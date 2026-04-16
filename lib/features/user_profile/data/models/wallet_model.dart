import '../../domain/entities/wallet.dart';

/// Wallet data model
class WalletModel extends Wallet {
  const WalletModel({
    required super.id,
    required super.userId,
    required super.amount,
    required super.holdAmount,
    required super.status,
    required super.walletId,
    super.createdBy,
    super.updatedBy,
    super.createdAt,
    super.updatedAt,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      userId: json['user_id'] as int? ?? 0,
      amount: (json['Amount'] as num?)?.toDouble() ?? 0.0,
      holdAmount: (json['HoldAmount'] as num?)?.toDouble() ?? 0.0,
      status: json['Status'] as bool? ?? true,
      walletId: json['wallet_id'] as int? ?? 0,
      createdBy: json['created_by'] as int?,
      updatedBy: json['updated_by'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'user_id': userId,
      'Amount': amount,
      'HoldAmount': holdAmount,
      'Status': status,
      'wallet_id': walletId,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (createdAt != null) 'created_at': createdAt?.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
