class LiveStats {
  final int viewerCount;
  final String duration;
  final GiftGoal? giftGoal;

  LiveStats({required this.viewerCount, required this.duration, this.giftGoal});
}

class GiftGoal {
  final String? giftId;
  final String? giftName;
  final String? emoji;
  final int? coinCost;
  final String? description;
  final int targetQuantity;
  final int currentQuantity;
  final bool isActive;

  GiftGoal({
    this.giftId,
    this.giftName,
    this.emoji,
    this.coinCost,
    this.description,
    required this.targetQuantity,
    required this.currentQuantity,
    required this.isActive,
  });
}
