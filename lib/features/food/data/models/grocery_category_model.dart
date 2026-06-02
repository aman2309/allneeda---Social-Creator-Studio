import '../../domain/entities/grocery_category.dart';

/// Grocery category data model
class GroceryCategoryModel extends GroceryCategory {
  const GroceryCategoryModel({
    required super.id,
    required super.name,
    required super.status,
    super.coverImage,
    super.groceryCategoryId,
    super.createdAt,
    super.updatedAt,
  });

  factory GroceryCategoryModel.fromJson(Map<String, dynamic> json) {
    return GroceryCategoryModel(
      id: json['_id'] as String,
      name: json['Name'] as String,
      status: json['Status'] as bool? ?? true,
      coverImage: json['Coverimage'] as String?,
      groceryCategoryId: json['Grocery_Categories_id'] as int?,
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
      'Name': name,
      'Status': status,
      'Coverimage': coverImage,
      'Grocery_Categories_id': groceryCategoryId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

