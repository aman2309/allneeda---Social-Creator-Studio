/// Item category entity
class ItemCategory {
  const ItemCategory({
    required this.id,
    required this.categoryName,
    required this.description,
    required this.status,
    required this.itemCategoryId,
    this.image,
    this.itemTypeId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String categoryName;
  final String description;
  final bool status;
  final int itemCategoryId;
  final String? image;
  final ItemType? itemTypeId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

/// Item type entity
class ItemType {
  const ItemType({
    required this.id,
    required this.name,
    required this.status,
    required this.itemTypeId,
  });

  final String id;
  final String name;
  final bool status;
  final int itemTypeId;
}

