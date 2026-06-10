import '../../domain/entities/room_category.dart';

/// Room Category data model
class RoomCategoryModel extends RoomCategory {
  const RoomCategoryModel({
    required super.id,
    required super.name,
    required super.description,
    required super.image,
    required super.emoji,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    super.createdBy,
    super.updatedBy,
    super.roomCategoriesId,
    super.numberOfRooms,
    super.typeOfCategory,
  });

  factory RoomCategoryModel.fromJson(Map<String, dynamic> json) {
    return RoomCategoryModel(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['Discription'] as String? ?? '',
      image: json['image'] as String? ?? '',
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
      roomCategoriesId: json['Room_Categories_id'] as int?,
      numberOfRooms: json['number_of_Rooms'] as int?,
      typeOfCategory: json['typeOfCategory'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'Discription': description,
      'image': image,
      'emozi': emoji,
      'Status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (roomCategoriesId != null) 'Room_Categories_id': roomCategoriesId,
      if (numberOfRooms != null) 'number_of_Rooms': numberOfRooms,
      if (typeOfCategory != null) 'typeOfCategory': typeOfCategory,
    };
  }
}
