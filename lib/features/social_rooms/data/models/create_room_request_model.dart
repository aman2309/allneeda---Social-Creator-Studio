/// Request model for creating a room
class CreateRoomRequestModel {
  const CreateRoomRequestModel({
    required this.roomCategoriesId,
    required this.roomSubCategoriesId,
    required this.roomName,
    required this.roomType,
    required this.title,
    required this.description,
    required this.coverImage,
    required this.url,
    required this.emoji,
    required this.status,
  });

  final int roomCategoriesId;
  final int roomSubCategoriesId;
  final String roomName;
  final String roomType;
  final String title;
  final String description;
  final String coverImage;
  final String url;
  final String emoji;
  final bool status;

  Map<String, dynamic> toJson() {
    return {
      'Room_Categories_id': roomCategoriesId,
      'Room_SubCategories_id': roomSubCategoriesId,
      'RoomName': roomName,
      'RoomType': roomType,
      'title': title,
      'Description': description,
      'CoverImage': coverImage,
      'url': url,
      'emozi': emoji,
      'Status': status,
    };
  }
}

