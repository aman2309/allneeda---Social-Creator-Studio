/// City entity
class City {
  const City({
    required this.id,
    required this.stateId,
    required this.name,
    required this.stateCode,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.cityId,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final int stateId;
  final String name;
  final String stateCode;
  final String countryCode;
  final double latitude;
  final double longitude;
  final bool status;
  final int cityId;
  final int? createdBy;
  final int? updatedBy;
  final String? createdAt;
  final String? updatedAt;
}



