import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/moderator_control.dart';

const _base = ModeratorControl(
  canRemoveViewers: true,
  canAddModerator: false,
  canInviteGuests: true,
  canAcceptGuestRequests: true,
  canAddEffects: false,
  canShareLive: true,
);

void main() {
  group('ModeratorControl value equality', () {
    test('two controls with identical fields are equal', () {
      const other = ModeratorControl(
        canRemoveViewers: true,
        canAddModerator: false,
        canInviteGuests: true,
        canAcceptGuestRequests: true,
        canAddEffects: false,
        canShareLive: true,
      );
      expect(_base, other);
      expect(_base.hashCode, other.hashCode);
    });

    test('copyWith with no changes produces an equal instance', () {
      expect(_base.copyWith(), _base);
    });

    test('each permission flag independently affects equality', () {
      expect(_base, isNot(_base.copyWith(canRemoveViewers: false)));
      expect(_base, isNot(_base.copyWith(canAddModerator: true)));
      expect(_base, isNot(_base.copyWith(canInviteGuests: false)));
      expect(_base, isNot(_base.copyWith(canAcceptGuestRequests: false)));
      expect(_base, isNot(_base.copyWith(canAddEffects: true)));
      expect(_base, isNot(_base.copyWith(canShareLive: false)));
    });
  });
}
