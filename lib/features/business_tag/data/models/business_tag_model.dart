import '../../domain/entities/business_tag.dart';

class BusinessTagModel extends BusinessTag {
  const BusinessTagModel({
    required super.id,
    required super.name,
    required super.googlePlaceId,
    super.category,
    super.title,
    super.description,
    super.slug,
    super.image,
    super.color,
    super.status = true,
    super.isStatic = false,
  });

  factory BusinessTagModel.fromJson(Map<String, dynamic> json) {
    return BusinessTagModel(
      id: _parseId(json),
      name: json['name']?.toString() ?? '',
      googlePlaceId: json['google_place_id']?.toString() ?? '',
      category: json['category']?.toString(),
      title: json['title']?.toString(),
      description:
      json['description']?.toString() ??
          json['Discription']?.toString(),
      slug: json['slug']?.toString(),
      image: json['image']?.toString(),
      color: json['color']?.toString(),
      status: json['Status'] as bool? ?? json['status'] as bool? ?? true,
      isStatic:
      json['isStatic'] as bool? ??
          json['is_static'] as bool? ??
          false,
    );
  }

  static int _parseId(Map<String, dynamic> json) {
    const idKeys = <String>[
      'BusinessTag_id',
      'businessTag_id',
      'BusinessTagId',
      'businessTagId',
      'id',
    ];

    for (final key in idKeys) {
      final parsed = _coerceToInt(json[key]);
      if (parsed != null && parsed > 0) {
        return parsed;
      }
    }

    final mongoId = json['_id'];

    if (mongoId is int && mongoId > 0) {
      return mongoId;
    }

    if (mongoId is String) {
      final parsed = int.tryParse(mongoId);
      if (parsed != null && parsed > 0) {
        return parsed;
      }
    }

    return 0;
  }

  static int? _coerceToInt(dynamic raw) {
    if (raw is int) return raw;
    if (raw is double) return raw.toInt();
    if (raw is String) return int.tryParse(raw);
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'BusinessTag_id': id,
      'google_place_id': googlePlaceId,
      'name': name,
      if (category != null) 'category': category,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (slug != null) 'slug': slug,
      if (image != null) 'image': image,
      if (color != null) 'color': color,
      'Status': status,
      'isStatic': isStatic,
    };
  }
}