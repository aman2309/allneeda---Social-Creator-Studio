class LiveGiftModel {
  final String id;
  final String name;
  final String emoji;
  final String? imageUrl;
  final int coinCost;
  final String description;

  const LiveGiftModel({
    required this.id,
    required this.name,
    required this.emoji,
    this.imageUrl,
    required this.coinCost,
    required this.description,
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