import '../../domain/entities/payment_method.dart';

/// Payment method data model
class PaymentMethodModel extends PaymentMethod {
  const PaymentMethodModel({
    required super.id,
    required super.paymentMethod,
    required super.emoji,
    required super.status,
    required super.paymentMethodId,
    super.createdBy,
    super.updatedBy,
    super.createdAt,
    super.updatedAt,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['_id'] as String? ?? json['id'] as String,
      paymentMethod: json['payment_method'] as String,
      emoji: json['emoji'] as String? ?? '',
      status: json['Status'] as bool? ?? json['status'] as bool? ?? true,
      paymentMethodId: json['payment_method_id'] as int,
      createdBy: json['created_by'] as int?,
      updatedBy: json['updated_by'] as int?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'payment_method': paymentMethod,
      'emoji': emoji,
      'Status': status,
      'payment_method_id': paymentMethodId,
      'created_by': createdBy,
      'updated_by': updatedBy,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

