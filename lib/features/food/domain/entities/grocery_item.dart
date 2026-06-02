/// Grocery item entity
class GroceryItem {
  const GroceryItem({
    required this.id,
    required this.name,
    required this.description,
    required this.unitPrice,
    required this.status,
    required this.categoryId,
    this.itemImage,
    this.unit,
    this.currentStock,
    this.minStock,
    this.supplierName,
    this.deliveryTime,
    this.groceryItemId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final double unitPrice;
  final bool status;
  final int categoryId;
  final String? itemImage;
  final String? unit;
  final int? currentStock;
  final int? minStock;
  final String? supplierName;
  final String? deliveryTime;
  final int? groceryItemId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

