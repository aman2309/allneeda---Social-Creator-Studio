import '../../domain/entities/restaurant_item_category.dart';

/// Restaurant item category data model
class RestaurantItemCategoryModel extends RestaurantItemCategory {
  const RestaurantItemCategoryModel({
    required super.id,
    required super.categoryName,
    required super.description,
    required super.status,
    super.image,
    super.restaurantItemCategoryId,
    super.createdAt,
    super.updatedAt,
  });

  factory RestaurantItemCategoryModel.fromJson(Map<String, dynamic> json) {
    return RestaurantItemCategoryModel(
      id: json['_id'] as String,
      categoryName: json['CategoryName'] as String,
      description: json['Description'] as String? ?? '',
      status: json['Status'] as bool? ?? true,
      image: json['image'] as String?,
      restaurantItemCategoryId: json['Restaurant_item_Category_id'] as int?,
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
      'image': image,
      'Restaurant_item_Category_id': restaurantItemCategoryId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

