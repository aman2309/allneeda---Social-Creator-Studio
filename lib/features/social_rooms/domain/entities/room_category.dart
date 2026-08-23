/// Room Category entity
class RoomCategory {
  const RoomCategory({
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
    this.numberOfRooms,
    this.typeOfCategory,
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
  final int? numberOfRooms;
  final String? typeOfCategory;
}
