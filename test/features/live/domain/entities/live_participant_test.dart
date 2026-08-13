import 'package:flutter_test/flutter_test.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_participant.dart';

LiveParticipant _participant({
  String appUserId = 'user-1',
  int agoraUid = 1001,
  String liveId = 'live-1',
  LiveParticipantRole role = LiveParticipantRole.coHost,
  int seatIndex = 1,
  String displayName = 'Alice',
  String? avatarUrl,
  bool isLocal = false,
  bool isMicrophoneMuted = false,
  bool isCameraEnabled = true,
  bool isVideoAvailable = true,
  bool isAudioAvailable = true,
  bool isSpeaking = false,
  LiveParticipantConnectionState connectionState =
      LiveParticipantConnectionState.connected,
  DateTime? joinedAt,
  LiveParticipantSource source = LiveParticipantSource.rtc,
}) {
  return LiveParticipant(
    appUserId: appUserId,
    agoraUid: agoraUid,
    liveId: liveId,
    role: role,
    seatIndex: seatIndex,
    displayName: displayName,
    avatarUrl: avatarUrl,
    isLocal: isLocal,
    isMicrophoneMuted: isMicrophoneMuted,
    isCameraEnabled: isCameraEnabled,
    isVideoAvailable: isVideoAvailable,
    isAudioAvailable: isAudioAvailable,
    isSpeaking: isSpeaking,
    connectionState: connectionState,
    joinedAt: joinedAt ?? DateTime(2026, 1, 1),
    source: source,
  );
}

void main() {
  group('LiveParticipant value equality', () {
    test('two participants with identical fields are equal', () {
      expect(_participant(), _participant());
      expect(_participant().hashCode, _participant().hashCode);
    });

    test('copyWith with no changes produces an equal instance', () {
      final original = _participant();
      expect(original.copyWith(), original);
    });

    // Each of these fields drives real UI (camera-off overlay, mute icon,
    // speaking glow, seat position, connection spinner, host-vs-guest
    // rendering) — regressing any of them out of `props` would silently
    // suppress the rebuild that state change is supposed to trigger.
    test('differs when appUserId changes', () {
      expect(
        _participant(appUserId: 'user-1'),
        isNot(_participant(appUserId: 'user-2')),
      );
    });

    test('differs when agoraUid changes', () {
      expect(_participant(agoraUid: 1), isNot(_participant(agoraUid: 2)));
    });

    test('differs when role changes', () {
      expect(
        _participant(role: LiveParticipantRole.host),
        isNot(_participant(role: LiveParticipantRole.audience)),
      );
    });

    test('differs when seatIndex changes', () {
      expect(_participant(seatIndex: 0), isNot(_participant(seatIndex: 1)));
    });

    test('differs when isCameraEnabled changes', () {
      expect(
        _participant(isCameraEnabled: true),
        isNot(_participant(isCameraEnabled: false)),
      );
    });

    test('differs when isMicrophoneMuted changes', () {
      expect(
        _participant(isMicrophoneMuted: false),
        isNot(_participant(isMicrophoneMuted: true)),
      );
    });

    test('differs when isSpeaking changes', () {
      expect(
        _participant(isSpeaking: false),
        isNot(_participant(isSpeaking: true)),
      );
    });

    test('differs when connectionState changes', () {
      expect(
        _participant(connectionState: LiveParticipantConnectionState.connected),
        isNot(
          _participant(
            connectionState: LiveParticipantConnectionState.reconnecting,
          ),
        ),
      );
    });

    test('differs when displayName or avatarUrl changes', () {
      expect(
        _participant(displayName: 'Alice'),
        isNot(_participant(displayName: 'Bob')),
      );
      expect(
        _participant(avatarUrl: 'https://a'),
        isNot(_participant(avatarUrl: 'https://b')),
      );
    });

    test('differs when isLocal or source changes', () {
      expect(_participant(isLocal: true), isNot(_participant(isLocal: false)));
      expect(
        _participant(source: LiveParticipantSource.rtc),
        isNot(_participant(source: LiveParticipantSource.socket)),
      );
    });

    test(
      'unrelated field changes do not mask a real change (sanity check on props completeness)',
      () {
        // If `props` were missing a field, this pair would incorrectly
        // compare equal even though isVideoAvailable/isAudioAvailable differ.
        expect(
          _participant(isVideoAvailable: true, isAudioAvailable: true),
          isNot(_participant(isVideoAvailable: false, isAudioAvailable: false)),
        );
      },
    );
  });
}
