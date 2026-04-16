import 'item_category.dart';

/// Shopping item entity
class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.name,
    required this.price,
    required this.itemId,
    required this.status,
    this.description,
    this.imageUrl,
    this.category,
    this.stock,
    this.hotDeals,
    this.todayDeals,
    this.serviceId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String? description;
  final double price;
  final int itemId;
  final bool status;
  final String? imageUrl;
  final ItemCategory? category;
  final int? stock;
  final bool? hotDeals;
  final bool? todayDeals;
  final String? serviceId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

