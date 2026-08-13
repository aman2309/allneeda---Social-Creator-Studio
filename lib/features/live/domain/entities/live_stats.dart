import 'package:equatable/equatable.dart';

class LiveStats {
  final int viewerCount;
  final String duration;
  final GiftGoal? giftGoal;

  LiveStats({required this.viewerCount, required this.duration, this.giftGoal});
}

class GiftGoal extends Equatable {
  final String? giftId;
  final String? giftName;
  final String? emoji;
  final String? imageUrl;
  final int? coinCost;
  final String? description;
  final int targetQuantity;
  final int currentQuantity;
  final bool isActive;

  const GiftGoal({
    this.giftId,
    this.giftName,
    this.emoji,
    this.imageUrl,
    this.coinCost,
    this.description,
    required this.targetQuantity,
    required this.currentQuantity,
    required this.isActive,
  });

  @override
  List<Object?> get props => [
    giftId,
    giftName,
    emoji,
    imageUrl,
    coinCost,
    description,
    targetQuantity,
    currentQuantity,
    isActive,
  ];
}
