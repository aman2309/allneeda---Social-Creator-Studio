/// Restaurant item category entity
class RestaurantItemCategory {
  const RestaurantItemCategory({
    required this.id,
    required this.categoryName,
    required this.description,
    required this.status,
    this.image,
    this.restaurantItemCategoryId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String categoryName;
  final String description;
  final bool status;
  final String? image;
  final int? restaurantItemCategoryId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

