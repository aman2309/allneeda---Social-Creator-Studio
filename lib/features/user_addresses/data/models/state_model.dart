import '../../domain/entities/state.dart';

/// State data model
class StateModel extends State {
  const StateModel({
    required super.id,
    required super.countryId,
    required super.name,
    required super.isoCode,
    required super.code,
    required super.countryCode,
    required super.status,
    required super.stateId,
    super.createdBy,
    super.updatedBy,
    super.createdAt,
    super.updatedAt,
  });

  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(
      id: json['_id'] as String? ?? json['id'] as String,
      countryId: json['country_id'] as int,
      name: json['name'] as String,
      isoCode: json['isoCode'] as String,
      code: json['code'] as String,
      countryCode: json['countryCode'] as String,
      status: json['status'] as bool? ?? true,
      stateId: json['state_id'] as int,
      createdBy: json['created_by'] as int?,
      updatedBy: json['updated_by'] as int?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'country_id': countryId,
      'name': name,
      'isoCode': isoCode,
      'code': code,
      'countryCode': countryCode,
      'status': status,
      'state_id': stateId,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }
}



