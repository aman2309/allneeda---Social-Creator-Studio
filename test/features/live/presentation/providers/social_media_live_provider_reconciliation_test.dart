import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mr_amani_customer_app/features/live/data/models/live_socket_events.dart';
import 'package:mr_amani_customer_app/features/live/data/services/live_socket_service.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_repository.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_streaming_repository.dart';
import 'package:mr_amani_customer_app/features/live/domain/usecases/discard_live_recording_use_case.dart';
import 'package:mr_amani_customer_app/features/live/domain/usecases/publish_live_replay_use_case.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';

class _MockLiveRepository extends Mock implements SocialMediaLiveRepository {}

class _MockPublishLiveReplayUseCase extends Mock
    implements PublishLiveReplayUseCase {}

class _MockDiscardLiveRecordingUseCase extends Mock
    implements DiscardLiveRecordingUseCase {}

class _MockLiveStreamingRepository extends Mock
    implements LiveStreamingRepository {}

/// A hand-written fake rather than a Mockito `Mock`: `SocialMediaLiveProvider`
/// subscribes to essentially every stream this interface exposes as soon as
/// `joinLiveRoom` runs, and Mockito's plain (non-code-generated) `when()`
/// stubbing for a long list of abstract generic-stream getters proved
/// unreliable in practice. A real class with real fields is simpler to
/// reason about and only needs the one stream this test actually drives.
class _FakeLiveSocketService implements LiveSocketService {
  final StreamController<List<LiveCoHostJoinedEvent>>
  _participantsSnapshotController =
      StreamController<List<LiveCoHostJoinedEvent>>.broadcast();

  void emitParticipantsSnapshot(List<LiveCoHostJoinedEvent> snapshot) {
    _participantsSnapshotController.add(snapshot);
  }

  Future<void> closeStreams() => _participantsSnapshotController.close();

  @override
  Stream<List<LiveCoHostJoinedEvent>> get participantsSnapshot =>
      _participantsSnapshotController.stream;

  @override
  Future<LiveSocketAck> joinLive({required String liveId}) async {
    return LiveSocketAck(success: true, message: 'ok');
  }

  @override
  Future<void> leaveLive() async {}

  @override
  Future<void> connect({
    required String baseUrl,
    required String accessToken,
  }) async {}

  @override
  Future<LiveSocketAck> notifyCoHostJoined({
    required String liveId,
    required String userId,
    required int agoraUid,
    required int seatIndex,
    required String role,
    required String firstName,
    required String lastName,
    String? userImage,
  }) async => LiveSocketAck(success: true, message: 'ok');

  @override
  Future<LiveSocketAck> notifyCoHostLeft({
    required String liveId,
    required String userId,
  }) async => LiveSocketAck(success: true, message: 'ok');

  @override
  Future<void> updateCoHostMediaState({
    required String liveId,
    required String userId,
    bool? microphoneMuted,
    bool? cameraEnabled,
  }) async {}

  @override
  Future<void> toggleLivePause({
    required String liveId,
    required bool isPaused,
  }) async {}

  @override
  Future<void> dispose() async {}

  @override
  Stream<LiveStatsEvent> get stats => const Stream.empty();
  @override
  Stream<LiveViewerEvent> get viewerJoined => const Stream.empty();
  @override
  Stream<String> get viewerLeft => const Stream.empty();
  @override
  Stream<LiveCommentEvent> get comments => const Stream.empty();
  @override
  Stream<LiveLikeEvent> get likes => const Stream.empty();
  @override
  Stream<LiveGiftEvent> get gifts => const Stream.empty();
  @override
  Stream<LiveViewerMutedEvent> get viewerMuted => const Stream.empty();
  @override
  Stream<LiveAnnouncementEvent> get announcements => const Stream.empty();
  @override
  Stream<LiveEndedEvent> get liveEnded => const Stream.empty();
  @override
  Stream<LiveStateChangedEvent> get liveStateChanged => const Stream.empty();
  @override
  Stream<LiveSessionSnapshotEvent> get sessionSnapshot => const Stream.empty();
  @override
  Stream<LiveGuestLimitUpdatedEvent> get guestLimitUpdated =>
      const Stream.empty();
  @override
  Stream<LiveSocketConnectionState> get connectionStatus =>
      const Stream.empty();
  @override
  Stream<LiveGuestRequestEvent> get guestRequestReceived =>
      const Stream.empty();
  @override
  Stream<LiveGuestAcceptedEvent> get guestRequestAccepted =>
      const Stream.empty();
  @override
  Stream<LiveGuestRejectedEvent> get guestRequestRejected =>
      const Stream.empty();
  @override
  Stream<LiveCoHostJoinedEvent> get coHostJoined => const Stream.empty();
  @override
  Stream<String> get coHostLeft => const Stream.empty();
  @override
  Stream<String> get coHostRemoved => const Stream.empty();
  @override
  Stream<LiveCoHostMediaStateEvent> get coHostMediaState =>
      const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get guestInviteReceived => const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get guestInviteAccepted => const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get guestInviteDeclined => const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get moderatorInviteReceived =>
      const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get moderatorInviteAccepted =>
      const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get moderatorInviteDeclined =>
      const Stream.empty();
  @override
  Stream<Map<String, dynamic>> get moderatorAdded => const Stream.empty();
}

LiveCoHostJoinedEvent _snapshotEntry({
  String liveId = 'live-1',
  String userId = 'cohost-1',
  int agoraUid = 2001,
  int seatIndex = 1,
  bool cameraEnabled = true,
  bool microphoneMuted = false,
}) {
  return LiveCoHostJoinedEvent(
    liveId: liveId,
    userId: userId,
    agoraUid: agoraUid,
    seatIndex: seatIndex,
    role: 'coHost',
    firstName: 'Co',
    lastName: 'Host',
    microphoneMuted: microphoneMuted,
    cameraEnabled: cameraEnabled,
  );
}

void main() {
  group('SocialMediaLiveProvider participant-snapshot reconciliation', () {
    late _FakeLiveSocketService socketService;
    late SocialMediaLiveProvider provider;

    setUp(() async {
      socketService = _FakeLiveSocketService();

      provider = SocialMediaLiveProvider(
        _MockLiveRepository(),
        socketService,
        _MockPublishLiveReplayUseCase(),
        _MockDiscardLiveRecordingUseCase(),
        _MockLiveStreamingRepository(),
      );

      await provider.joinLiveRoom('live-1');
    });

    tearDown(() async {
      provider.dispose();
      await socketService.closeStreams();
    });

    test(
      'a snapshot with a genuinely new participant notifies once and adds it',
      () async {
        var notifyCount = 0;
        provider.addListener(() => notifyCount++);

        socketService.emitParticipantsSnapshot([_snapshotEntry()]);
        await Future<void>.delayed(Duration.zero);

        expect(provider.participants, hasLength(1));
        expect(provider.participants.single.appUserId, 'cohost-1');
        expect(notifyCount, 1);
      },
    );

    test(
      'repeating the exact same snapshot does not notify again (the equality-driven dedup)',
      () async {
        socketService.emitParticipantsSnapshot([_snapshotEntry()]);
        await Future<void>.delayed(Duration.zero);

        var notifyCount = 0;
        provider.addListener(() => notifyCount++);

        // Identical snapshot content, fresh event objects (mirrors a
        // real repeated socket broadcast of unchanged state).
        socketService.emitParticipantsSnapshot([_snapshotEntry()]);
        await Future<void>.delayed(Duration.zero);

        expect(
          notifyCount,
          0,
          reason:
              'LiveParticipant value equality should recognize this as "no real '
              'change" and skip notifyListeners, which is exactly what stops a '
              'high-frequency snapshot stream from forcing a full-screen rebuild '
              'when nothing actually changed',
        );
        expect(provider.participants, hasLength(1));
      },
    );

    test(
      'a snapshot with an actual field change (camera toggled) notifies and updates',
      () async {
        socketService.emitParticipantsSnapshot([
          _snapshotEntry(cameraEnabled: true),
        ]);
        await Future<void>.delayed(Duration.zero);
        expect(provider.participants.single.isCameraEnabled, isTrue);

        var notifyCount = 0;
        provider.addListener(() => notifyCount++);

        socketService.emitParticipantsSnapshot([
          _snapshotEntry(cameraEnabled: false),
        ]);
        await Future<void>.delayed(Duration.zero);

        expect(
          notifyCount,
          1,
          reason: 'a real field change must still notify exactly once',
        );
        expect(provider.participants.single.isCameraEnabled, isFalse);
      },
    );

    test(
      'a snapshot removing a participant notifies and shrinks the list',
      () async {
        socketService.emitParticipantsSnapshot([
          _snapshotEntry(agoraUid: 2001),
        ]);
        await Future<void>.delayed(Duration.zero);
        expect(provider.participants, hasLength(1));

        var notifyCount = 0;
        provider.addListener(() => notifyCount++);

        socketService.emitParticipantsSnapshot(const []);
        await Future<void>.delayed(Duration.zero);

        expect(provider.participants, isEmpty);
        expect(notifyCount, 1);
      },
    );
  });
}
