import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/features/live/data/models/live_socket_events.dart';

void main() {
  group('LiveSocketAck', () {
    test('parses canonical join acknowledgement data', () {
      final ack = LiveSocketAck.fromJson({
        'success': true,
        'code': 'LIVE_JOINED',
        'message': 'Joined live',
        'data': {
          'liveId': '6a5e1028477adc07f18269e3',
          'socialMediaLiveId': 480,
          'status': 'active',
          'version': 12,
        },
      });

      expect(ack.success, isTrue);
      expect(ack.code, 'LIVE_JOINED');
      expect(ack.liveId, '6a5e1028477adc07f18269e3');
      expect(ack.socialMediaLiveId, 480);
      expect(ack.status, 'active');
      expect(ack.version, 12);
    });

    test('parses LIVE_ENDED acknowledgement', () {
      final ack = LiveSocketAck.fromJson({
        'success': false,
        'code': 'LIVE_ENDED',
        'message': 'Live has ended',
        'data': {
          'liveId': '6a5e1028477adc07f18269e3',
          'socialMediaLiveId': '480',
          'status': 'ended',
          'version': '18',
        },
      });

      expect(ack.success, isFalse);
      expect(ack.code, 'LIVE_ENDED');
      expect(ack.socialMediaLiveId, 480);
      expect(ack.status, 'ended');
      expect(ack.version, 18);
    });
  });

  test('LiveEndedEvent parses corrected backend payload', () {
    final event = LiveEndedEvent.fromJson({
      'liveId': '6a5e1028477adc07f18269e3',
      'socialMediaLiveId': 480,
      'status': 'ended',
      'endedBy': 41,
      'endedAt': '2026-07-20T11:17:14.263Z',
      'duration': '00.08.42',
      'version': 18,
      'recording': {
        'recordingId': '680ca3dd6945e4e6a94a2cb05f56dcbf',
        'status': 'processing',
      },
    });

    expect(event.liveId, '6a5e1028477adc07f18269e3');
    expect(event.socialMediaLiveId, 480);
    expect(event.status, 'ended');
    expect(event.endedBy, '41');
    expect(event.endedAt, DateTime.parse('2026-07-20T11:17:14.263Z'));
    expect(event.duration, '00.08.42');
    expect(event.version, 18);
    expect(event.recording?['status'], 'processing');
  });

  test('session snapshot excludes viewer records from broadcaster grid', () {
    final event = LiveSessionSnapshotEvent.fromJson({
      'liveId': '6a5e1028477adc07f18269e3',
      'socialMediaLiveId': 480,
      'status': 'active',
      'startedAt': '2026-07-20T11:50:00.000Z',
      'duration': '00.05.12',
      'version': 12,
      'participants': [
        {
          'userId': 'cohost-id',
          'role': 'coHost',
          'seatIndex': 1,
          'agoraUid': 2002,
          'microphoneMuted': false,
          'cameraEnabled': true,
        },
        {'userId': 'viewer-id', 'role': 'viewer', 'isMuted': false},
      ],
    });

    expect(event.socialMediaLiveId, 480);
    expect(event.participants, hasLength(1));
    expect(event.participants.single.userId, 'cohost-id');
    expect(event.participants.single.liveId, '6a5e1028477adc07f18269e3');
  });

  test('session snapshot parses maxGuestSlots when the backend sends it', () {
    final event = LiveSessionSnapshotEvent.fromJson({
      'liveId': '6a5e1028477adc07f18269e3',
      'socialMediaLiveId': 480,
      'status': 'active',
      'startedAt': '2026-07-20T11:50:00.000Z',
      'duration': '00.05.12',
      'version': 12,
      'maxGuestSlots': 5,
      'participants': [],
    });

    expect(event.maxGuestSlots, 5);
  });

  test('session snapshot leaves maxGuestSlots null when omitted', () {
    final event = LiveSessionSnapshotEvent.fromJson({
      'liveId': '6a5e1028477adc07f18269e3',
      'socialMediaLiveId': 480,
      'status': 'active',
      'startedAt': '2026-07-20T11:50:00.000Z',
      'duration': '00.05.12',
      'version': 12,
      'participants': [],
    });

    expect(event.maxGuestSlots, isNull);
  });

  group('LiveGuestLimitUpdatedEvent', () {
    test('parses a host-changed guest limit', () {
      final event = LiveGuestLimitUpdatedEvent.fromJson({
        'liveId': '6a5e1028477adc07f18269e3',
        'socialMediaLiveId': 480,
        'maxGuestSlots': 5,
        'version': 7,
      });

      expect(event.liveId, '6a5e1028477adc07f18269e3');
      expect(event.socialMediaLiveId, 480);
      expect(event.maxGuestSlots, 5);
      expect(event.version, 7);
    });

    test('falls back to socialMediaLiveId when liveId is missing', () {
      final event = LiveGuestLimitUpdatedEvent.fromJson({
        'socialMediaLiveId': 480,
        'maxGuestSlots': 3,
        'version': 1,
      });

      expect(event.liveId, '480');
    });
  });
}
