import '../../domain/entities/live_gift.dart';

class LiveGiftModel extends LiveGift {
  const LiveGiftModel({
    required super.id,
    required super.name,
    required super.emoji,
    super.imageUrl,
    required super.coinCost,
    required super.description,
  });

  factory LiveGiftModel.fromJson(Map<String, dynamic> json) {
    return LiveGiftModel(
      id: json["_id"] ?? "",
      name: json["name"] ?? "",
      emoji: json["emoji"] ?? "",
      imageUrl: json["imageUrl"],
      coinCost: json["coinCost"] ?? 0,
      description: json["description"] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "name": name,
      "emoji": emoji,
      "imageUrl": imageUrl,
      "coinCost": coinCost,
      "description": description,
    };
  }
}
