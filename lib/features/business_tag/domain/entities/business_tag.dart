/// Business tag entity for tagging businesses on reels/posts.
class BusinessTag {
  const BusinessTag({
    required this.id,
    required this.name,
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

  /// True for in-app master list tags; API expects the [name] string, not [id].
  final bool isStatic;
  final String? category;
  final String? title;
  final String? description;
  final String? slug;
  final String? image;
  final String? color;
  final bool status;
}
