class LiveGoalRequest {
  final String giftId;

  final String description;

  final int targetQuantity;

  final bool autoAddToFutureLives;

  const LiveGoalRequest({
    required this.giftId,
    required this.description,
    required this.targetQuantity,
    required this.autoAddToFutureLives,
  });

  Map<String, dynamic> toJson() {
    return {
      "giftId": giftId,
      "description": description,
      "targetQuantity": targetQuantity,
      "autoAddToFutureLives": autoAddToFutureLives,
    };
  }
}
