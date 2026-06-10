/// State entity
class State {
  const State({
    required this.id,
    required this.countryId,
    required this.name,
    required this.isoCode,
    required this.code,
    required this.countryCode,
    required this.status,
    required this.stateId,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final int countryId;
  final String name;
  final String isoCode;
  final String code;
  final String countryCode;
  final bool status;
  final int stateId;
  final int? createdBy;
  final int? updatedBy;
  final String? createdAt;
  final String? updatedAt;
}



