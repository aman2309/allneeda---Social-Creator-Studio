class LiveGoal {
  final String giftId;
  final String giftName;
  final String emoji;
  final String? imageUrl;
  final int coinCost;
  final String description;
  final int targetQuantity;
  final int currentQuantity;
  final DateTime? expiresAt;
  final bool autoAddToFutureLives;
  final bool isActive;

  const LiveGoal({
    required this.giftId,
    required this.giftName,
    required this.emoji,
    this.imageUrl,
    required this.coinCost,
    required this.description,
    required this.targetQuantity,
    required this.currentQuantity,
    this.expiresAt,
    required this.autoAddToFutureLives,
    required this.isActive,
  });
}
