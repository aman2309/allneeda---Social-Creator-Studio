// import '../../domain/entities/wallet.dart';
//
// /// Wallet data model
// class WalletModel extends Wallet {
//   const WalletModel({
//     required super.id,
//     required super.userId,
//     required super.amount,
//     required super.holdAmount,
//     required super.status,
//     required super.walletId,
//     super.createdBy,
//     super.updatedBy,
//     super.createdAt,
//     super.updatedAt,
//   });
//
//   static int? _parseOptionalInt(dynamic value) {
//     if (value == null) return null;
//     if (value is int) return value;
//     if (value is num) return value.toInt();
//     if (value is String) return int.tryParse(value);
//     if (value is Map<String, dynamic>) {
//       return _parseOptionalInt(value['user_id'] ?? value['userId']);
//     }
//     return null;
//   }
//
//   static int _parseInt(dynamic value) {
//     return _parseOptionalInt(value) ?? 0;
//   }
//
//   factory WalletModel.fromJson(Map<String, dynamic> json) {
//     return WalletModel(
//       id: json['_id'] as String? ?? json['id'] as String? ?? '',
//       userId: _parseInt(json['user_id'] ?? json['userId']),
//       amount: (json['Amount'] as num?)?.toDouble() ?? 0.0,
//       holdAmount: (json['HoldAmount'] as num?)?.toDouble() ?? 0.0,
//       status: json['Status'] as bool? ?? true,
//       walletId: _parseInt(json['wallet_id'] ?? json['walletId']),
//       createdBy: _parseOptionalInt(json['created_by'] ?? json['createdBy']),
//       updatedBy: _parseOptionalInt(json['updated_by'] ?? json['updatedBy']),
//       createdAt: json['created_at'] != null
//           ? DateTime.tryParse(json['created_at'] as String)
//           : null,
//       updatedAt: json['updated_at'] != null
//           ? DateTime.tryParse(json['updated_at'] as String)
//           : null,
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       '_id': id,
//       'user_id': userId,
//       'Amount': amount,
//       'HoldAmount': holdAmount,
//       'Status': status,
//       'wallet_id': walletId,
//       if (createdBy != null) 'created_by': createdBy,
//       if (updatedBy != null) 'updated_by': updatedBy,
//       if (createdAt != null) 'created_at': createdAt?.toIso8601String(),
//       if (updatedAt != null) 'updated_at': updatedAt?.toIso8601String(),
//     };
//   }
// }
