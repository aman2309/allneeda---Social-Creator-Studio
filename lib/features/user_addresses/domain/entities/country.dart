/// Country entity
class Country {
  const Country({
    required this.id,
    required this.name,
    required this.status,
    required this.countryId,
    this.createdBy,
    this.updatedBy,
    this.timezones,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final bool status;
  final int countryId;
  final int? createdBy;
  final int? updatedBy;
  final List<String>? timezones;
  final String? createdAt;
  final String? updatedAt;
}



