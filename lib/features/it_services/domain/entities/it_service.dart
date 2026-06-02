/// IT service entity
class ItService {
  const ItService({
    required this.id,
    required this.name,
    required this.description,
    this.price,
    this.imageUrl,
    this.category,
    this.serviceType,
  });

  final String id;
  final String name;
  final String description;
  final double? price;
  final String? imageUrl;
  final String? category;
  final String? serviceType;
}

