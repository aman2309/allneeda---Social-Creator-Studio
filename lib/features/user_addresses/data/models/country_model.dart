import '../../domain/entities/country.dart';

/// Country data model
class CountryModel extends Country {
  const CountryModel({
    required super.id,
    required super.name,
    required super.status,
    required super.countryId,
    super.createdBy,
    super.updatedBy,
    super.timezones,
    super.createdAt,
    super.updatedAt,
  });

  factory CountryModel.fromJson(Map<String, dynamic> json) {
    return CountryModel(
      id: json['_id'] as String? ?? json['id'] as String,
      name: json['name'] as String,
      status: json['status'] as bool? ?? true,
      countryId: json['country_id'] as int,
      createdBy: json['created_by'] as int?,
      updatedBy: json['updated_by'] as int?,
      timezones: json['timezones'] != null
          ? (json['timezones'] as List<dynamic>)
                .map((e) => e.toString())
                .toList()
          : null,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'status': status,
      'country_id': countryId,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (timezones != null) 'timezones': timezones,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    };
  }
}
