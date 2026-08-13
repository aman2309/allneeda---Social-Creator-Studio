import '../../domain/entities/live_stats.dart';

class LiveStatsResponseModel {
  final bool success;
  final String message;
  final LiveStatsModel data;

  LiveStatsResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LiveStatsResponseModel.fromJson(Map<String, dynamic> json) {
    return LiveStatsResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: LiveStatsModel.fromJson(json['data'] ?? {}),
    );
  }
}

class LiveStatsModel extends LiveStats {
  LiveStatsModel({
    required super.viewerCount,
    required super.duration,
    super.giftGoal,
  });

  factory LiveStatsModel.fromJson(Map<String, dynamic> json) {
    return LiveStatsModel(
      viewerCount: json['viewerCount'] ?? 0,
      duration: json['duration'] ?? "00:00:00",
      giftGoal: json['giftGoal'] == null
          ? null
          : GiftGoalModel.fromJson(json['giftGoal']),
    );
  }
}

class GiftGoalModel extends GiftGoal {
  const GiftGoalModel({
    super.giftId,
    super.giftName,
    super.emoji,
    super.imageUrl,
    super.coinCost,
    super.description,
    required super.targetQuantity,
    required super.currentQuantity,
    required super.isActive,
  });

  factory GiftGoalModel.fromJson(Map<String, dynamic> json) {
    return GiftGoalModel(
      giftId: json['giftId'],
      giftName: json['giftName'],
      emoji: json['emoji'],
      imageUrl: json['imageUrl'] ?? json['giftImage'],
      coinCost: json['coinCost'],
      description: json['description'],
      targetQuantity: json['targetQuantity'] ?? 0,
      currentQuantity: json['currentQuantity'] ?? 0,
      isActive: json['isActive'] ?? false,
    );
  }
}
