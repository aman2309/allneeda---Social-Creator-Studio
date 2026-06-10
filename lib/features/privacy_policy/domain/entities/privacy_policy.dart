/// Privacy policy entity
class PrivacyPolicy {
  const PrivacyPolicy({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.status,
    required this.privacyPolicyId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final String emoji;
  final bool status;
  final int privacyPolicyId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

