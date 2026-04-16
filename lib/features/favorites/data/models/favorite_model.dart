import '../../domain/entities/favorite.dart';

/// Favorite item data model
class FavoriteItemModel extends FavoriteItem {
  const FavoriteItemModel({
    required super.id,
    required super.name,
    required super.description,
    required super.price,
    super.imageUrl,
    super.deliveryTime,
    super.rating,
    super.categoryName,
    super.unit,
    super.currentStock,
    super.minStock,
    super.supplierName,
    super.serviceId,
  });

  factory FavoriteItemModel.fromJson(Map<String, dynamic> json) {
    final category = json['Restaurant_item_Category_id'] as Map<String, dynamic>?;
    
    return FavoriteItemModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      description: json['Description'] as String? ?? json['description'] as String? ?? '',
      price: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['item_image'] as String?,
      deliveryTime: json['DeliveryTime'] as String? ?? json['deliveryTime'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
      categoryName: category?['CategoryName'] as String?,
      unit: json['unit'] as String?,
      currentStock: json['CurrentStock'] as int? ?? json['currentStock'] as int?,
      minStock: json['minStock'] as int?,
      supplierName: json['SupplierName'] as String? ?? json['supplierName'] as String?,
      serviceId: json['service_id']?.toString() ?? json['serviceId']?.toString(),
    );
  }
}

/// Favorite data model
class FavoriteModel extends Favorite {
  const FavoriteModel({
    required super.id,
    required super.item,
    required super.status,
    super.favoriteId,
    super.createdAt,
    super.updatedAt,
  });

  factory FavoriteModel.fromJson(Map<String, dynamic> json) {
    final itemData = json['Item_id'] as Map<String, dynamic>?;
    final favoriteId = json['MyFavorites_id'] as int?;
    final createdAt = json['created_at'] as String?;
    final updatedAt = json['updated_at'] as String?;

    return FavoriteModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      item: itemData != null
          ? FavoriteItemModel.fromJson(itemData)
          : const FavoriteItemModel(
              id: '',
              name: '',
              description: '',
              price: 0.0,
            ),
      status: json['Status'] as bool? ?? json['status'] as bool? ?? false,
      favoriteId: favoriteId,
      createdAt: createdAt != null ? DateTime.tryParse(createdAt) : null,
      updatedAt: updatedAt != null ? DateTime.tryParse(updatedAt) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'Item_id': (item as FavoriteItemModel).toJson(),
      'Status': status,
      'MyFavorites_id': favoriteId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

extension FavoriteItemModelExtension on FavoriteItemModel {
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'Description': description,
      'unitPrice': price,
      'item_image': imageUrl,
      'DeliveryTime': deliveryTime,
      'rating': rating,
      'unit': unit,
      'CurrentStock': currentStock,
      'minStock': minStock,
      'SupplierName': supplierName,
      'service_id': serviceId,
    };
  }
}

