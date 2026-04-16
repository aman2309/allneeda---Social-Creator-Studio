import '../../domain/entities/catering_type.dart';

/// Catering type data model
class CateringTypeModel extends CateringType {
  const CateringTypeModel({
    required super.id,
    required super.name,
    required super.status,
    super.cateringTypeId,
    super.createdAt,
    super.updatedAt,
  });

  factory CateringTypeModel.fromJson(Map<String, dynamic> json) {
    return CateringTypeModel(
      id: json['_id'] as String,
      name: json['name'] as String,
      status: json['Status'] as bool? ?? true,
      cateringTypeId: json['Catering_Type_id'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'Status': status,
      'Catering_Type_id': cateringTypeId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

