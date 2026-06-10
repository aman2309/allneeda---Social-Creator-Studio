import '../../domain/entities/room.dart';

/// Room data model
class RoomModel extends Room {
  const RoomModel({
    required super.id,
    required super.roomCategoriesId,
    required super.roomName,
    required super.roomType,
    required super.title,
    required super.description,
    required super.coverImage,
    required super.url,
    required super.emoji,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    super.createdBy,
    super.updatedBy,
    super.roomsId,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['_id'] as String? ?? '',
      roomCategoriesId: json['Room_Categories_id'] as int? ?? 0,
      roomName: json['RoomName'] as String? ?? '',
      roomType: json['RoomType'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['Description'] as String? ?? '',
      coverImage: json['CoverImage'] as String? ?? '',
      url: json['url'] as String? ?? '',
      emoji: json['emozi'] as String? ?? '',
      status: json['Status'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
      createdBy: json['created_by'] as int?,
      updatedBy: json['updated_by'] as int?,
      roomsId: json['Rooms_id'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'Room_Categories_id': roomCategoriesId,
      'RoomName': roomName,
      'RoomType': roomType,
      'title': title,
      'Description': description,
      'CoverImage': coverImage,
      'url': url,
      'emozi': emoji,
      'Status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (roomsId != null) 'Rooms_id': roomsId,
    };
  }
}
