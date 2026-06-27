class LiveGoalModel {
  final String giftId;
  final String giftName;
  final String emoji;
  final int coinCost;

  final String description;

  final int targetQuantity;

  final int currentQuantity;

  final DateTime? expiresAt;

  final bool autoAddToFutureLives;

  final bool isActive;

  const LiveGoalModel({
    required this.giftId,
    required this.giftName,
    required this.emoji,
    required this.coinCost,
    required this.description,
    required this.targetQuantity,
    required this.currentQuantity,
    required this.expiresAt,
    required this.autoAddToFutureLives,
    required this.isActive,
  });

  factory LiveGoalModel.fromJson(Map<String, dynamic> json) {
    return LiveGoalModel(
      giftId: json["giftId"] ?? "",
      giftName: json["giftName"] ?? "",
      emoji: json["emoji"] ?? "",
      coinCost: json["coinCost"] ?? 0,
      description: json["description"] ?? "",
      targetQuantity: json["targetQuantity"] ?? 0,
      currentQuantity: json["currentQuantity"] ?? 0,
      expiresAt: json["expiresAt"] == null
          ? null
          : DateTime.parse(json["expiresAt"]),
      autoAddToFutureLives:
      json["autoAddToFutureLives"] ?? false,
      isActive: json["isActive"] ?? false,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      "giftId": giftId,
      "description": description,
      "targetQuantity": targetQuantity,
      "autoAddToFutureLives": autoAddToFutureLives,
    };
  }

  LiveGoalModel copyWith({
    String? giftId,
    String? giftName,
    String? emoji,
    int? coinCost,
    String? description,
    int? targetQuantity,
    int? currentQuantity,
    DateTime? expiresAt,
    bool? autoAddToFutureLives,
    bool? isActive,
  }) {
    return LiveGoalModel(
      giftId: giftId ?? this.giftId,
      giftName: giftName ?? this.giftName,
      emoji: emoji ?? this.emoji,
      coinCost: coinCost ?? this.coinCost,
      description: description ?? this.description,
      targetQuantity: targetQuantity ?? this.targetQuantity,
      currentQuantity: currentQuantity ?? this.currentQuantity,
      expiresAt: expiresAt ?? this.expiresAt,
      autoAddToFutureLives:
      autoAddToFutureLives ??
          this.autoAddToFutureLives,
      isActive: isActive ?? this.isActive,
    );
  }
}