import '../../domain/entities/city.dart';

/// City data model
class CityModel extends City {
  const CityModel({
    required super.id,
    required super.stateId,
    required super.name,
    required super.stateCode,
    required super.countryCode,
    required super.latitude,
    required super.longitude,
    required super.status,
    required super.cityId,
    super.createdBy,
    super.updatedBy,
    super.createdAt,
    super.updatedAt,
  });

  factory CityModel.fromJson(Map<String, dynamic> json) {
    return CityModel(
      id: json['_id'] as String? ?? json['id'] as String,
      stateId: json['state_id'] as int,
      name: json['name'] as String,
      stateCode: json['stateCode'] as String,
      countryCode: json['countryCode'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      status: json['status'] as bool? ?? true,
      cityId: json['city_id'] as int,
      createdBy: json['created_by'] as int?,
      updatedBy: json['updated_by'] as int?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'state_id': stateId,
      'name': name,
      'stateCode': stateCode,
      'countryCode': countryCode,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'city_id': cityId,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }
}



