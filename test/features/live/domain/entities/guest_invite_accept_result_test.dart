import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/guest_invite_accept_result.dart';

void main() {
  test('parses guest invite publisher credentials', () {
    final result = GuestInviteAcceptResult.fromJson({
      'token': '0068c3-token',
      'uid': '123456',
      'channelName': 'live_665e9f1234abcd5678ef0044',
      'appId': 'a1b2c3',
      'seatIndex': '1',
    });

    expect(result.token, '0068c3-token');
    expect(result.uid, 123456);
    expect(result.channelName, 'live_665e9f1234abcd5678ef0044');
    expect(result.appId, 'a1b2c3');
    expect(result.seatIndex, 1);
  });
}
