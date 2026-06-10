/// Favorite item entity
class FavoriteItem {
  const FavoriteItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
    this.deliveryTime,
    this.rating,
    this.categoryName,
    this.unit,
    this.currentStock,
    this.minStock,
    this.supplierName,
    this.serviceId,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final String? deliveryTime;
  final double? rating;
  final String? categoryName;
  final String? unit;
  final int? currentStock;
  final int? minStock;
  final String? supplierName;
  final String? serviceId;
}

/// Favorite entity
class Favorite {
  const Favorite({
    required this.id,
    required this.item,
    required this.status,
    this.favoriteId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final FavoriteItem item;
  final bool status;
  final int? favoriteId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

