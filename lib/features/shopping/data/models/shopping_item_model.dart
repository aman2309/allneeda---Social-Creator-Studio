import '../../domain/entities/shopping_item.dart';
import 'item_category_model.dart';

/// Shopping item data model
class ShoppingItemModel extends ShoppingItem {
  const ShoppingItemModel({
    required super.id,
    required super.name,
    required super.price,
    required super.itemId,
    required super.status,
    super.description,
    super.imageUrl,
    super.category,
    super.stock,
    super.hotDeals,
    super.todayDeals,
    super.serviceId,
    super.createdAt,
    super.updatedAt,
  });

  factory ShoppingItemModel.fromJson(Map<String, dynamic> json) {
    // Extract service_id from service_id object
    String? serviceId;
    if (json['service_id'] != null) {
      if (json['service_id'] is Map<String, dynamic>) {
        serviceId = json['service_id']['_id'] as String?;
      } else if (json['service_id'] is String) {
        serviceId = json['service_id'] as String;
      }
    }

    return ShoppingItemModel(
      id: json['_id'] as String,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      price: (json['item_price'] as num?)?.toDouble() ?? 0.0,
      itemId: json['Item_id'] as int? ?? 0,
      status: json['status'] as bool? ?? false,
      imageUrl: json['item_image'] as String?,
      category: json['item_Category_id'] != null
          ? ItemCategoryModel.fromJson(
              json['item_Category_id'] as Map<String, dynamic>)
          : null,
      stock: json['Stock_count'] as int?,
      hotDeals: json['hotDeals'] as bool?,
      todayDeals: json['todayDeals'] as bool?,
      serviceId: serviceId,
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
      'name': name,
      'description': description,
      'item_price': price,
      'Item_id': itemId,
      'status': status,
      'item_image': imageUrl,
      'item_Category_id': category != null
          ? (category as ItemCategoryModel).toJson()
          : null,
      'Stock_count': stock,
      'hotDeals': hotDeals,
      'todayDeals': todayDeals,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

