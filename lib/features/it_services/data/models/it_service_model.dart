import '../../domain/entities/it_service.dart';

/// IT service data model
class ItServiceModel extends ItService {
  const ItServiceModel({
    required super.id,
    required super.name,
    required super.description,
    super.price,
    super.imageUrl,
    super.category,
    super.serviceType,
  });

  factory ItServiceModel.fromJson(Map<String, dynamic> json) {
    return ItServiceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: json['price'] as double?,
      imageUrl: json['imageUrl'] as String?,
      category: json['category'] as String?,
      serviceType: json['serviceType'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'serviceType': serviceType,
    };
  }
}

