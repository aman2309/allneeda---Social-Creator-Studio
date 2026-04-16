/// Grocery category entity
class GroceryCategory {
  const GroceryCategory({
    required this.id,
    required this.name,
    required this.status,
    this.coverImage,
    this.groceryCategoryId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final bool status;
  final String? coverImage;
  final int? groceryCategoryId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

