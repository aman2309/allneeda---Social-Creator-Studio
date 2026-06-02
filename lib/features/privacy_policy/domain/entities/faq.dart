/// FAQ entity
class Faq {
  const Faq({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.status,
    required this.faqId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String emoji;
  final bool status;
  final int faqId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

