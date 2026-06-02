/// Room entity
class Room {
  const Room({
    required this.id,
    required this.roomCategoriesId,
    required this.roomName,
    required this.roomType,
    required this.title,
    required this.description,
    required this.coverImage,
    required this.url,
    required this.emoji,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.roomsId,
  });

  final String id;
  final int roomCategoriesId;
  final String roomName;
  final String roomType;
  final String title;
  final String description;
  final String coverImage;
  final String url;
  final String emoji;
  final bool status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? createdBy;
  final int? updatedBy;
  final int? roomsId;
}
