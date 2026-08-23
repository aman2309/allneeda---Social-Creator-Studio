class BusinessTag {
  const BusinessTag({
    required this.id,
    required this.name,
    required this.googlePlaceId,
    this.category,
    this.title,
    this.description,
    this.slug,
    this.image,
    this.color,
    this.status = true,
    this.isStatic = false,
  });

  final int id;
  final String name;

  /// Unique for Google businesses
  final String googlePlaceId;

  final bool isStatic;
  final String? category;
  final String? title;
  final String? description;
  final String? slug;
  final String? image;
  final String? color;
  final bool status;
}
