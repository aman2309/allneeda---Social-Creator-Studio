/// Model for a virtual coin gift card from api/v2/GiftCardsVirtualCoin/getAll
class GiftCardModel {
  const GiftCardModel({
    required this.id,
    required this.name,
    required this.image,
    required this.coin,
    required this.status,
    this.giftCardVirtualCoinId,
  });

  final String id;
  final String name;
  final String image;
  final int coin;
  final bool status;
  final int? giftCardVirtualCoinId;

  factory GiftCardModel.fromJson(Map<String, dynamic> json) {
    return GiftCardModel(
      id: json['_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      image: json['image'] as String? ?? '',
      coin: _parseInt(json['coin']) ?? 0,
      status: json['Status'] as bool? ?? true,
      giftCardVirtualCoinId: _parseInt(json['GiftCardVirtualCoin_id']),
    );
  }

  static int? _parseInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }
}
