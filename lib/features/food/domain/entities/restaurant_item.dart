/// Restaurant item entity
class RestaurantItem {
  const RestaurantItem({
    required this.id,
    required this.name,
    required this.description,
    required this.unitPrice,
    required this.status,
    this.businessBranchId,
    this.restaurantItemCategoryId,
    this.currentStock,
    this.unit,
    this.minStock,
    this.supplierName,
    this.deliveryTime,
    this.itemImage,
    this.createdAt,
    this.updatedAt,
    this.restaurantItemsId,
    this.serviceId,
    this.rating,
    this.isFavourite,
    this.favoriteId,
  });

  final String id;
  final String name;
  final String description;
  final double unitPrice;
  final bool status;
  final int? businessBranchId;
  final int? restaurantItemCategoryId;
  final int? currentStock;
  final String? unit;
  final int? minStock;
  final String? supplierName;
  final String? deliveryTime;
  final String? itemImage;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? restaurantItemsId;
  final String? serviceId;
  final double? rating;
  final bool? isFavourite;
  final String? favoriteId;
}

