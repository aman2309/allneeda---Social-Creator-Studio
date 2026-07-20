import '../../domain/entities/faq.dart';

/// FAQ data model
class FaqModel extends Faq {
  const FaqModel({
    required super.id,
    required super.title,
    required super.description,
    required super.emoji,
    required super.status,
    required super.faqId,
    super.createdAt,
    super.updatedAt,
  });

  factory FaqModel.fromJson(Map<String, dynamic> json) {
    return FaqModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description:
          json['Description'] as String? ??
          json['description'] as String? ??
          '',
      emoji: json['emozi'] as String? ?? json['emoji'] as String? ?? '',
      status: json['Status'] as bool? ?? json['status'] as bool? ?? false,
      faqId: json['faq_id'] as int? ?? json['faqId'] as int? ?? 0,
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
      'faq_id': faqId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
