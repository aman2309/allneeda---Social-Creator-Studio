import '../../domain/entities/item_category.dart';

/// Item category data model
class ItemCategoryModel extends ItemCategory {
  const ItemCategoryModel({
    required super.id,
    required super.categoryName,
    required super.description,
    required super.status,
    required super.itemCategoryId,
    super.image,
    super.itemTypeId,
    super.createdAt,
    super.updatedAt,
  });

  factory ItemCategoryModel.fromJson(Map<String, dynamic> json) {
    return ItemCategoryModel(
      id: json['_id'] as String,
      categoryName: json['CategoryName'] as String? ?? '',
      description: json['Description'] as String? ?? '',
      status: json['Status'] as bool? ?? false,
      itemCategoryId: json['item_Category_id'] as int? ?? 0,
      image: json['image'] as String?,
      itemTypeId: json['item_type_id'] != null
          ? ItemTypeModel.fromJson(json['item_type_id'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'CategoryName': categoryName,
      'Description': description,
      'Status': status,
      'item_Category_id': itemCategoryId,
      'image': image,
      'item_type_id': itemTypeId != null
          ? (itemTypeId as ItemTypeModel).toJson()
          : null,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

/// Item type data model
class ItemTypeModel extends ItemType {
  const ItemTypeModel({
    required super.id,
    required super.name,
    required super.status,
    required super.itemTypeId,
  });

  factory ItemTypeModel.fromJson(Map<String, dynamic> json) {
    return ItemTypeModel(
      id: json['_id'] as String,
      name: json['name'] as String? ?? '',
      status: json['status'] as bool? ?? false,
      itemTypeId: json['Item_type_id'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'status': status,
      'Item_type_id': itemTypeId,
    };
  }
}

