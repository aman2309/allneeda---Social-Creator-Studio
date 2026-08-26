class LiveGift {
  final String id;
  final String name;
  final String emoji;
  final String? imageUrl;
  final int coinCost;
  final String description;

  const LiveGift({
    required this.id,
    required this.name,
    required this.emoji,
    this.imageUrl,
    required this.coinCost,
    required this.description,
  });
}
