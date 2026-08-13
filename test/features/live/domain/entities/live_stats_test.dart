import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_stats.dart';

GiftGoal _goal({
  String? giftId = 'gift-1',
  String? giftName = 'Rose',
  String? emoji = '🌹',
  String? imageUrl,
  int? coinCost = 10,
  String? description,
  int targetQuantity = 100,
  int currentQuantity = 10,
  bool isActive = true,
}) {
  return GiftGoal(
    giftId: giftId,
    giftName: giftName,
    emoji: emoji,
    imageUrl: imageUrl,
    coinCost: coinCost,
    description: description,
    targetQuantity: targetQuantity,
    currentQuantity: currentQuantity,
    isActive: isActive,
  );
}

void main() {
  group('GiftGoal value equality', () {
    test('two goals with identical fields are equal', () {
      expect(_goal(), _goal());
      expect(_goal().hashCode, _goal().hashCode);
    });

    test(
      'differs when currentQuantity changes (the field the progress pill displays)',
      () {
        expect(_goal(currentQuantity: 10), isNot(_goal(currentQuantity: 11)));
      },
    );

    test('differs when targetQuantity changes', () {
      expect(_goal(targetQuantity: 100), isNot(_goal(targetQuantity: 200)));
    });

    test('differs when isActive changes', () {
      expect(_goal(isActive: true), isNot(_goal(isActive: false)));
    });

    test(
      'differs when giftId, giftName, emoji, imageUrl, coinCost, or description changes',
      () {
        expect(_goal(giftId: 'a'), isNot(_goal(giftId: 'b')));
        expect(_goal(giftName: 'Rose'), isNot(_goal(giftName: 'Diamond')));
        expect(_goal(emoji: '🌹'), isNot(_goal(emoji: '💎')));
        expect(_goal(imageUrl: 'a.png'), isNot(_goal(imageUrl: 'b.png')));
        expect(_goal(coinCost: 10), isNot(_goal(coinCost: 20)));
        expect(_goal(description: 'a'), isNot(_goal(description: 'b')));
      },
    );
  });
}
