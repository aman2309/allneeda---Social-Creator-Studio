/// Food item entity
class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
    this.category,
    this.restaurantId,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;
  final String? category;
  final String? restaurantId;
}

