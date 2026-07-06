class LiveStatsResponseModel {
  final bool success;
  final String message;
  final LiveStatsModel data;

  LiveStatsResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LiveStatsResponseModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return LiveStatsResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: LiveStatsModel.fromJson(
        json['data'] ?? {},
      ),
    );
  }
}

class LiveStatsModel {
  final int viewerCount;
  final String duration;
  final GiftGoalModel? giftGoal;

  LiveStatsModel({
    required this.viewerCount,
    required this.duration,
    this.giftGoal,
  });

  factory LiveStatsModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return LiveStatsModel(
      viewerCount: json['viewerCount'] ?? 0,
      duration: json['duration'] ?? "00:00:00",
      giftGoal: json['giftGoal'] == null
          ? null
          : GiftGoalModel.fromJson(
        json['giftGoal'],
      ),
    );
  }
}

class GiftGoalModel {
  final String? giftId;
  final String? giftName;
  final String? emoji;
  final int? coinCost;
  final String? description;
  final int targetQuantity;
  final int currentQuantity;
  final bool isActive;

  GiftGoalModel({
    this.giftId,
    this.giftName,
    this.emoji,
    this.coinCost,
    this.description,
    required this.targetQuantity,
    required this.currentQuantity,
    required this.isActive,
  });

  factory GiftGoalModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return GiftGoalModel(
      giftId: json['giftId'],
      giftName: json['giftName'],
      emoji: json['emoji'],
      coinCost: json['coinCost'],
      description: json['description'],
      targetQuantity: json['targetQuantity'] ?? 0,
      currentQuantity: json['currentQuantity'] ?? 0,
      isActive: json['isActive'] ?? false,
    );
  }
}