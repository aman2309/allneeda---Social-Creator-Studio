import '../../domain/entities/grocery_item.dart';

/// Grocery item data model
class GroceryItemModel extends GroceryItem {
  const GroceryItemModel({
    required super.id,
    required super.name,
    required super.description,
    required super.unitPrice,
    required super.status,
    required super.categoryId,
    super.itemImage,
    super.unit,
    super.currentStock,
    super.minStock,
    super.supplierName,
    super.deliveryTime,
    super.groceryItemId,
    super.createdAt,
    super.updatedAt,
  });

  factory GroceryItemModel.fromJson(Map<String, dynamic> json) {
    // Extract category ID from nested object or direct field
    int categoryId;
    if (json['Grocery_Categories_id'] is Map<String, dynamic>) {
      final categoryObj = json['Grocery_Categories_id'] as Map<String, dynamic>;
      categoryId = categoryObj['Grocery_Categories_id'] as int? ?? 0;
    } else {
      categoryId = json['Grocery_Categories_id'] as int? ?? 0;
    }

    return GroceryItemModel(
      id: json['_id'] as String,
      name: json['name'] as String,
      description: json['Description'] as String? ?? '',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      status: json['Status'] as bool? ?? true,
      categoryId: categoryId,
      itemImage: json['item_image'] as String?,
      unit: json['unit'] as String?,
      currentStock: json['CurrentStock'] as int?,
      minStock: json['minStock'] as int?,
      supplierName: json['SupplierName'] as String?,
      deliveryTime: json['DeliveryTime'] as String?,
      groceryItemId: json['Grocery_Items_id'] as int?,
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
      'Description': description,
      'unitPrice': unitPrice,
      'Status': status,
      'Grocery_Categories_id': categoryId,
      'item_image': itemImage,
      'unit': unit,
      'CurrentStock': currentStock,
      'minStock': minStock,
      'SupplierName': supplierName,
      'DeliveryTime': deliveryTime,
      'Grocery_Items_id': groceryItemId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}

