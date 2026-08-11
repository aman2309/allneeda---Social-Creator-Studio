import '../../domain/entities/live_goal.dart';

class LiveGoalModel extends LiveGoal {
  const LiveGoalModel({
    required super.giftId,
    required super.giftName,
    required super.emoji,
    super.imageUrl,
    required super.coinCost,
    required super.description,
    required super.targetQuantity,
    required super.currentQuantity,
    super.expiresAt,
    required super.autoAddToFutureLives,
    required super.isActive,
  });

  factory LiveGoalModel.fromJson(Map<String, dynamic> json) {
    return LiveGoalModel(
      giftId: json["giftId"] ?? "",
      giftName: json["giftName"] ?? "",
      emoji: json["emoji"] ?? "",
      imageUrl: json["imageUrl"] ?? json["giftImage"],
      coinCost: json["coinCost"] ?? 0,
      description: json["description"] ?? "",
      targetQuantity: json["targetQuantity"] ?? 0,
      currentQuantity: json["currentQuantity"] ?? 0,
      expiresAt: json["expiresAt"] == null
          ? null
          : DateTime.parse(json["expiresAt"]),
      autoAddToFutureLives: json["autoAddToFutureLives"] ?? false,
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
    String? imageUrl,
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
      imageUrl: imageUrl ?? this.imageUrl,
      coinCost: coinCost ?? this.coinCost,
      description: description ?? this.description,
      targetQuantity: targetQuantity ?? this.targetQuantity,
      currentQuantity: currentQuantity ?? this.currentQuantity,
      expiresAt: expiresAt ?? this.expiresAt,
      autoAddToFutureLives: autoAddToFutureLives ?? this.autoAddToFutureLives,
      isActive: isActive ?? this.isActive,
    );
  }
}
