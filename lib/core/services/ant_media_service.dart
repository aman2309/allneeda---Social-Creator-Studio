import 'dart:io';

import 'package:ant_media_flutter/ant_media_flutter.dart';
import 'package:flutter/foundation.dart';

/// Ant Media Server configuration (flyweis app on try.antmedia.io)
class AntMediaConfig {
  static const String domain = 'try.antmedia.io';
  static const String applicationName = 'flyweis';

  /// WebSocket URL for Ant Media Server
  static String get websocketUrl => 'wss://$domain/$applicationName/websocket';

  /// MP4 playback URL for a recorded Ant Media stream (VOD).
  static String? vodMp4Url(String? streamId) {
    if (streamId == null || streamId.isEmpty) return null;
    return 'https://$domain/$applicationName/streams/$streamId.mp4';
  }
}

/// Service for Ant Media WebRTC streaming (publish and play).
/// Replaces Restream flow - uses Ant Media Cloud (try.antmedia.io).
class AntMediaService extends ChangeNotifier {
  AntMediaService._();
  static final AntMediaService instance = AntMediaService._();

  bool _isPublishing = false;
  bool _isPlaying = false;

  bool get isPublishing => _isPublishing;
  bool get isPlaying => _isPlaying;

  /// Start foreground service (Android). Permissions are requested only in
  /// the onboarding flow. Callers must check PermissionHelper before publish/play.
  Future<void> initialize() async {
    if (Platform.isAndroid) {
      try {
        await AntMediaFlutter.startForegroundService();
      } catch (e) {
        debugPrint(
          'AntMediaService: Foreground service failed (non-fatal): $e',
        );
      }
    }
  }

  /// Publish stream to Ant Media Server.
  /// [streamId] - unique per creator (e.g. AntMedia_{userId}_{timestamp}).
  /// [roomId] - room ID for multi-host; host and co-hosts use same room to publish together.
  /// [isAudioOnly] when true, disables camera (audio-only live, same as Agora).
  /// Uses prepare() + delayed publish() as per official example.
  Future<void> publish({
    required String streamId,
    String? roomId,
    required void Function(dynamic stream) onLocalStream,
    required void Function(HelperState state) onStateChange,
    void Function(dynamic stream)? onAddRemoteStream,
    void Function(dynamic stream)? onRemoveRemoteStream,
    bool isAudioOnly = false,
  }) async {
    if (_isPublishing) {
      debugPrint('AntMediaService: Already publishing');
      return;
    }

    await initialize();

    final effectiveRoomId = roomId ?? '';
    debugPrint(
      'AntMediaService: Preparing to publish - '
      'url=${AntMediaConfig.websocketUrl}, streamId=$streamId, roomId=$effectiveRoomId',
    );

    /// Disable camera for audio-only. SDK has no mediaConstraints; we use toggleCam(false).
    /// Call immediately and with delays to ensure it sticks (anthelper may not be ready).
    void disableCameraForAudioOnly() {
      // Immediate attempt (anthelper may already be set)
      AntMediaFlutter.anthelper?.toggleCam(false);
      // Retry with delays (anthelper is set when native WebRTC is ready)
      for (final delay in [
        const Duration(milliseconds: 50),
        const Duration(milliseconds: 300),
        const Duration(milliseconds: 800),
        const Duration(milliseconds: 1900), // Just before publish (2s)
      ]) {
        Future.delayed(delay, () {
          AntMediaFlutter.anthelper?.toggleCam(false);
        });
      }
    }

    void wrappedOnLocalStream(dynamic stream) {
      if (isAudioOnly) {
        disableCameraForAudioOnly();
      }
      onLocalStream(stream);
    }

    void wrappedOnStateChange(HelperState state) {
      if (state == HelperState.CallStateNew) {
        _isPublishing = true;
        if (isAudioOnly) {
          disableCameraForAudioOnly();
        }
        notifyListeners();
      } else if (state == HelperState.CallStateBye ||
          state == HelperState.ConnectionClosed ||
          state == HelperState.ConnectionError) {
        _isPublishing = false;
        notifyListeners();
      }
      onStateChange(state);
    }

    final iceServers = [
      {'url': 'stun:stun.l.google.com:19302'},
    ];

    AntMediaFlutter.prepare(
      AntMediaConfig.websocketUrl,
      streamId,
      effectiveRoomId, // roomID - host and co-hosts use same room
      '', // token
      AntMediaType.Publish,
      false, // userScreen - camera, not screen share
      wrappedOnStateChange,
      wrappedOnLocalStream,
      onAddRemoteStream ?? (_) {},
      (dc) => debugPrint('AntMediaService: DataChannel state=${dc.state}'),
      (channel, message, isReceived) {},
      (streams) {},
      onRemoveRemoteStream ?? (_) {},
      iceServers,
      (command, mapData) =>
          debugPrint('AntMediaService: Server $command $mapData'),
    );

    // Call publish() after 2 seconds as per official example
    Future.delayed(const Duration(seconds: 2), () {
      AntMediaFlutter.anthelper?.publish(
        streamId,
        '', // token
        '', // subscriber id
        '', // subscriber code
        streamId, // stream name
        '', // main track
        '', // metadata
      );
    });
  }

  /// Join conference room as co-host. Uses AntMediaType.Conference to join the
  /// same room as the host (not create a separate stream). Co-host publishes
  /// their own stream into the existing room. See:
  /// https://github.com/ant-media/WebRTC-Flutter-SDK/blob/main/example/SampleProject/lib/conference.dart
  Future<void> joinConference({
    required String roomId,
    required String streamId,
    required void Function(dynamic stream) onLocalStream,
    required void Function(HelperState state) onStateChange,
    void Function(dynamic stream)? onAddRemoteStream,
    void Function(dynamic stream)? onRemoveRemoteStream,
    void Function(dynamic streams)? onUpdateConferenceUser,
    bool isAudioOnly = false,
  }) async {
    if (_isPublishing) {
      debugPrint('AntMediaService: Already in conference');
      return;
    }

    await initialize();

    debugPrint(
      'AntMediaService: Joining conference - roomId=$roomId, streamId=$streamId',
    );

    void disableCameraForAudioOnly() {
      AntMediaFlutter.anthelper?.toggleCam(false);
      for (final delay in [
        const Duration(milliseconds: 50),
        const Duration(milliseconds: 300),
        const Duration(milliseconds: 800),
      ]) {
        Future.delayed(delay, () {
          AntMediaFlutter.anthelper?.toggleCam(false);
        });
      }
    }

    void wrappedOnLocalStream(dynamic stream) {
      if (isAudioOnly) {
        disableCameraForAudioOnly();
      }
      onLocalStream(stream);
    }

    void wrappedOnStateChange(HelperState state) {
      if (state == HelperState.CallStateNew) {
        _isPublishing = true;
        if (isAudioOnly) {
          disableCameraForAudioOnly();
        }
        notifyListeners();
      } else if (state == HelperState.CallStateBye ||
          state == HelperState.ConnectionClosed ||
          state == HelperState.ConnectionError) {
        _isPublishing = false;
        notifyListeners();
      }
      onStateChange(state);
    }

    final iceServers = [
      {'url': 'stun:stun.l.google.com:19302'},
    ];

    AntMediaFlutter.connect(
      AntMediaConfig.websocketUrl,
      streamId,
      roomId,
      '',
      AntMediaType.Conference,
      false,
      wrappedOnStateChange,
      wrappedOnLocalStream,
      onAddRemoteStream ?? (_) {},
      (dc) => debugPrint('AntMediaService: DataChannel state=${dc.state}'),
      (channel, message, isReceived) {},
      onUpdateConferenceUser ?? (_) {},
      onRemoveRemoteStream ?? (_) {},
      iceServers,
      (command, mapData) =>
          debugPrint('AntMediaService: Conference $command $mapData'),
    );
  }

  /// Play stream from Ant Media Server.
  /// [streamId] - from antmedia_streamId (e.g. AntMedia_26_1772704995369).
  /// Always stops any existing play session first to ensure clean re-join on
  /// tab return or pull-to-refresh.
  Future<void> play({
    required String streamId,
    required void Function(dynamic stream) onAddRemoteStream,
    required void Function(HelperState state) onStateChange,
    void Function(dynamic stream)? onRemoveRemoteStream,
  }) async {
    // Ensure clean state before connecting (handles tab return, refresh, etc.)
    await stopPlaying();
    // Brief delay so native SDK fully releases before reconnect (avoids black/ended on refresh)
    await Future.delayed(const Duration(milliseconds: 400));

    await initialize();

    debugPrint(
      'AntMediaService: Connecting to play - '
      'url=${AntMediaConfig.websocketUrl}, streamId=$streamId',
    );

    final iceServers = [
      {'url': 'stun:stun.l.google.com:19302'},
    ];

    AntMediaFlutter.connect(
      AntMediaConfig.websocketUrl,
      streamId,
      '',
      '',
      AntMediaType.Play,
      false,
      onStateChange,
      (_) {}, // onLocalStream - not used for play
      onAddRemoteStream,
      (dc) {},
      (channel, message, isReceived) {},
      (streams) {},
      onRemoveRemoteStream ?? (_) {},
      iceServers,
      (command, mapData) {
        if (command == 'notification' &&
            mapData['definition'] == 'play_started') {
          AntMediaFlutter.anthelper?.getStreamInfo(streamId);
        }
      },
    );

    _isPlaying = true;
    notifyListeners();
  }

  /// Stop publishing
  Future<void> stopPublishing() async {
    if (!_isPublishing) return;
    try {
      AntMediaFlutter.anthelper?.bye();
      AntMediaFlutter.anthelper?.close();
    } catch (e) {
      debugPrint('AntMediaService: Error stopping publish: $e');
    }
    _isPublishing = false;
    notifyListeners();
  }

  /// Stop playing. Always attempts cleanup so re-join works after tab switch/refresh.
  Future<void> stopPlaying() async {
    try {
      AntMediaFlutter.anthelper?.bye();
      AntMediaFlutter.anthelper?.close();
    } catch (e) {
      debugPrint('AntMediaService: Error stopping play: $e');
    }
    _isPlaying = false;
    notifyListeners();
  }

  /// Switch camera (when publishing)
  void switchCamera() {
    AntMediaFlutter.anthelper?.switchCamera();
  }

  /// Mute/unmute microphone (when publishing)
  void muteMic(bool mute) {
    AntMediaFlutter.anthelper?.muteMic(mute);
  }

  /// Toggle camera on/off (when publishing)
  void toggleCam(bool state) {
    AntMediaFlutter.anthelper?.toggleCam(state);
  }
}
