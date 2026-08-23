import '../../domain/entities/privacy_policy.dart';

/// Privacy policy data model
class PrivacyPolicyModel extends PrivacyPolicy {
  const PrivacyPolicyModel({
    required super.id,
    required super.title,
    required super.description,
    required super.emoji,
    required super.status,
    required super.privacyPolicyId,
    super.createdAt,
    super.updatedAt,
  });

  factory PrivacyPolicyModel.fromJson(Map<String, dynamic> json) {
    return PrivacyPolicyModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description:
          json['Description'] as String? ??
          json['description'] as String? ??
          '',
      emoji: json['emozi'] as String? ?? json['emoji'] as String? ?? '',
      status: json['Status'] as bool? ?? json['status'] as bool? ?? false,
      privacyPolicyId:
          json['Privacy_Policy_id'] as int? ??
          json['privacyPolicyId'] as int? ??
          0,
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
      'title': title,
      'Description': description,
      'emozi': emoji,
      'Status': status,
      'Privacy_Policy_id': privacyPolicyId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
