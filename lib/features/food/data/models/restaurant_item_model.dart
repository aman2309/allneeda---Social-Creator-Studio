import '../../domain/entities/restaurant_item.dart';

/// Restaurant item data model
class RestaurantItemModel extends RestaurantItem {
  const RestaurantItemModel({
    required super.id,
    required super.name,
    required super.description,
    required super.unitPrice,
    required super.status,
    super.businessBranchId,
    super.restaurantItemCategoryId,
    super.currentStock,
    super.unit,
    super.minStock,
    super.supplierName,
    super.deliveryTime,
    super.itemImage,
    super.createdAt,
    super.updatedAt,
    super.restaurantItemsId,
    super.serviceId,
    super.rating,
    super.isFavourite,
    super.favoriteId,
  });

  factory RestaurantItemModel.fromJson(Map<String, dynamic> json) {
    // Extract business branch ID from nested object or direct field
    int? businessBranchId;
    if (json['business_Branch_id'] != null) {
      final branchData = json['business_Branch_id'];
      if (branchData is Map<String, dynamic>) {
        businessBranchId = branchData['business_Branch_id'] as int?;
      } else if (branchData is int) {
        businessBranchId = branchData;
      }
    }

    // Extract category ID from nested object or direct field
    int? categoryId;
    if (json['Restaurant_item_Category_id'] != null) {
      final categoryData = json['Restaurant_item_Category_id'];
      if (categoryData is Map<String, dynamic>) {
        categoryId = categoryData['Restaurant_item_Category_id'] as int?;
      } else if (categoryData is int) {
        categoryId = categoryData;
      } else if (categoryData is String) {
        // Handle case where it might be a string ID
        categoryId = int.tryParse(categoryData);
      }
    }

    // Extract service_id from nested object
    String? serviceId;
    if (json['service_id'] != null) {
      final serviceData = json['service_id'];
      if (serviceData is Map<String, dynamic>) {
        serviceId = serviceData['_id'] as String?;
      } else if (serviceData is String) {
        serviceId = serviceData;
      }
    }

    return RestaurantItemModel(
      id: json['_id'] as String,
      name: json['name'] as String? ?? '',
      description: json['Description'] as String? ?? '',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      status: json['Status'] as bool? ?? true,
      businessBranchId: businessBranchId,
      restaurantItemCategoryId: categoryId,
      currentStock: json['CurrentStock'] as int?,
      unit: json['unit'] as String?,
      minStock: json['minStock'] as int?,
      supplierName: json['SupplierName'] as String?,
      deliveryTime: json['DeliveryTime'] as String?,
      itemImage: json['item_image'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
      restaurantItemsId: json['Restaurant_Items_id'] as int?,
      serviceId: serviceId,
      rating: (json['rating'] as num?)?.toDouble(),
      isFavourite: json['isFavourite'] as bool? ?? false,
      favoriteId: json['favoriteId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'Description': description,
      'unitPrice': unitPrice,
      'Status': status,
      'business_Branch_id': businessBranchId,
      'Restaurant_item_Category_id': restaurantItemCategoryId,
      'CurrentStock': currentStock,
      'unit': unit,
      'minStock': minStock,
      'SupplierName': supplierName,
      'DeliveryTime': deliveryTime,
      'item_image': itemImage,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'Restaurant_Items_id': restaurantItemsId,
      'service_id': serviceId,
      'rating': rating,
      'isFavourite': isFavourite,
      'favoriteId': favoriteId,
    };
  }
}

