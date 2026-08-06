import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mr_amani_customer_app/features/live/data/services/live_socket_service.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_repository.dart';
import 'package:mr_amani_customer_app/features/live/domain/usecases/discard_live_recording_use_case.dart';
import 'package:mr_amani_customer_app/features/live/domain/usecases/publish_live_replay_use_case.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_streaming_repository.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';

class _MockLiveRepository extends Mock implements SocialMediaLiveRepository {}

class _MockLiveSocketService extends Mock implements LiveSocketService {}

class _MockPublishLiveReplayUseCase extends Mock
    implements PublishLiveReplayUseCase {}

class _MockDiscardLiveRecordingUseCase extends Mock
    implements DiscardLiveRecordingUseCase {}

class _MockLiveStreamingRepository extends Mock
    implements LiveStreamingRepository {}

SocialMediaLiveProvider _createProvider() {
  return SocialMediaLiveProvider(
    _MockLiveRepository(),
    _MockLiveSocketService(),
    _MockPublishLiveReplayUseCase(),
    _MockDiscardLiveRecordingUseCase(),
    _MockLiveStreamingRepository(),
  );
}

LiveParticipant _coHost({
  required String userId,
  required int uid,
  required int seatIndex,
}) {
  return LiveParticipant(
    appUserId: userId,
    agoraUid: uid,
    liveId: 'live-id',
    role: LiveParticipantRole.coHost,
    seatIndex: seatIndex,
    displayName: userId,
    connectionState: LiveParticipantConnectionState.connected,
    joinedAt: DateTime(2026),
  );
}

void main() {
  group('co-host RTC disconnect lifecycle', () {
    testWidgets(
      'keeps the seat during grace period and restores it on rejoin',
      (tester) async {
        final provider = _createProvider();
        provider.onLocalParticipantJoined(
          _coHost(userId: 'cohost-1', uid: 2001, seatIndex: 1),
        );

        provider.onAgoraUserOffline(2001);

        expect(provider.participants, hasLength(1));
        expect(
          provider.participants.single.connectionState,
          LiveParticipantConnectionState.reconnecting,
        );

        await tester.pump(const Duration(seconds: 9));
        provider.onAgoraUserJoined(2001);
        await tester.pump(
          SocialMediaLiveProvider.participantReconnectGracePeriod,
        );

        expect(provider.participants, hasLength(1));
        expect(
          provider.participants.single.connectionState,
          LiveParticipantConnectionState.connected,
        );
      },
    );

    testWidgets('removes a co-host that does not reconnect before timeout', (
      tester,
    ) async {
      final provider = _createProvider();
      provider.onLocalParticipantJoined(
        _coHost(userId: 'cohost-1', uid: 2001, seatIndex: 1),
      );

      provider.onAgoraUserOffline(2001);
      await tester.pump(
        SocialMediaLiveProvider.participantReconnectGracePeriod,
      );

      expect(provider.participants, isEmpty);
    });
  });

  testWidgets('forced removal removes and notifies only the targeted co-host', (
    tester,
  ) async {
    final provider = _createProvider();
    provider.onLocalParticipantJoined(
      _coHost(userId: 'cohost-1', uid: 2001, seatIndex: 1),
    );
    provider.onLocalParticipantJoined(
      _coHost(userId: 'cohost-2', uid: 2002, seatIndex: 2),
    );
    final removedUserIds = <String>[];
    provider.onRemoved.listen(removedUserIds.add);

    provider.handleCoHostRemoved('cohost-1');
    await tester.pump();

    expect(provider.participants.map((participant) => participant.appUserId), [
      'cohost-2',
    ]);
    expect(removedUserIds, ['cohost-1']);
  });

  test('normal co-host leave removes only the leaving participant', () {
    final provider = _createProvider();
    provider.onLocalParticipantJoined(
      _coHost(userId: 'cohost-1', uid: 2001, seatIndex: 1),
    );
    provider.onLocalParticipantJoined(
      _coHost(userId: 'cohost-2', uid: 2002, seatIndex: 2),
    );

    provider.handleCoHostLeft('cohost-2');

    expect(provider.participants.map((participant) => participant.appUserId), [
      'cohost-1',
    ]);
  });
}
