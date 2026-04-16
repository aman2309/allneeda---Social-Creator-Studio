/// Room Sub Category entity
class RoomSubCategory {
  const RoomSubCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.emoji,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.roomCategoriesId,
    this.roomSubCategoriesId,
  });

  final String id;
  final String name;
  final String description;
  final String image;
  final String emoji;
  final bool status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? createdBy;
  final int? updatedBy;
  final int? roomCategoriesId;
  final int? roomSubCategoriesId;
}
