/// Catering type entity
class CateringType {
  const CateringType({
    required this.id,
    required this.name,
    required this.status,
    this.cateringTypeId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final bool status;
  final int? cateringTypeId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

