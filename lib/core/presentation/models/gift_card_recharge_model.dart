/// Model for gift card recharge options from api/v2/GiftCardsRechargeCoin/getAll
class GiftCardRechargeModel {
  const GiftCardRechargeModel({
    required this.id,
    required this.coin,
    required this.price,
    required this.status,
    this.giftCardRechargeCoinId,
  });

  final String id;
  final int coin;
  final double price;
  final bool status;
  final int? giftCardRechargeCoinId;

  factory GiftCardRechargeModel.fromJson(Map<String, dynamic> json) {
    final priceVal = json['price'];
    final price = priceVal is int
        ? priceVal.toDouble()
        : (priceVal is num ? priceVal.toDouble() : 0.0);
    return GiftCardRechargeModel(
      id: json['_id'] as String? ?? '',
      coin: json['coin'] as int? ?? 0,
      price: price,
      status: json['Status'] as bool? ?? true,
      giftCardRechargeCoinId: json['giftCardRechargeCoin_id'] as int?,
    );
  }
}
