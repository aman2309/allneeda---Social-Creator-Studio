import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_end_reason.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_streaming_repository.dart';
import 'package:mr_amani_customer_app/core/services/restream_oauth_service.dart';
import 'package:mr_amani_customer_app/core/services/restream_service.dart';
import 'comment_manager.dart';

/// Manager for live streaming operations (Agora and Restream)
class SocialLiveStreamingManager {
  final CommentManager _commentManager;
  SocialLiveStreamingManager(this._commentManager);

  CommentManager get commentManager => _commentManager;

  final LiveStreamingRepository _liveStreamingService =
      sl<LiveStreamingRepository>();
  final RestreamService _restreamService = RestreamService.instance;
  final RestreamOAuthService _oauthService = RestreamOAuthService.instance;

  bool get isInitialized => _liveStreamingService.isInitialized;
  bool get isStreaming => _liveStreamingService.isStreaming;

  /// Configure Restream service
  Future<bool> configureRestream({
    required String rtmpUrl,
    required String streamKey,
  }) async {
    try {
      _restreamService.configure(
        enabled: true,
        rtmpUrl: rtmpUrl,
        streamKey: streamKey,
      );
      return true;
    } catch (e) {
      debugPrint('Failed to configure Restream: $e');
      return false;
    }
  }

  /// Authenticate with Restream OAuth
  Future<bool> authenticateRestream() async {
    try {
      if (!_oauthService.isAuthenticated) {
        final success = await _oauthService.authenticate();
        if (!success) {
          debugPrint('Restream OAuth authentication failed');
          return false;
        }
      }
      return true;
    } catch (e) {
      debugPrint('Failed to authenticate Restream: $e');
      return false;
    }
  }

  /// Get Restream credentials
  Future<({String? rtmpUrl, String? streamKey})>
  getRestreamCredentials() async {
    try {
      final streamKey = await _oauthService.getStreamKey();
      final rtmpUrl = await _oauthService.getRtmpUrl();
      return (rtmpUrl: rtmpUrl, streamKey: streamKey);
    } catch (e) {
      debugPrint('Failed to get Restream credentials: $e');
      return (rtmpUrl: null, streamKey: null);
    }
  }

  /// Start live streaming.
  ///
  /// This now uses the SocialMedia_Live/create API inside
  /// [LiveStreamingService.startStreaming] to obtain the Agora token and
  /// channel, instead of calling the `/api/v2/Agora/generateAccessToken`
  /// endpoint directly.
  Future<bool> startLiveStreaming({
    required String liveSubject,
    VoidCallback? onSuccess,
    ValueChanged<String>? onError,
  }) async {
    debugPrint('SocialLiveStreamingManager.startLiveStreaming() called');

    try {
      // Start Agora streaming using SocialMedia_Live/create API for token
      // This waits for channel join callback
      debugPrint(
        'Manager: Starting Agora streaming using SocialMedia_Live/create...',
      );
      final channelJoined = await _liveStreamingService.startStreaming(
        liveSubject: liveSubject,
      );
      debugPrint('Manager: startStreaming returned: $channelJoined');
      debugPrint(
        '  - Service state: streaming=${_liveStreamingService.isStreaming}, joined=${_liveStreamingService.isChannelJoined}',
      );

      if (!channelJoined) {
        final error = 'Failed to join Agora channel';
        debugPrint('Manager: Channel join returned false, aborting');
        onError?.call(error);
        return false;
      }

      // If Restream is configured and enabled, start RTMP push
      // This is now safe to call because channel is confirmed joined
      if (_restreamService.isEnabled && _restreamService.isConfigured()) {
        debugPrint('Manager: Step 4 - Starting RTMP push to Restream...');
        debugPrint('  - Restream enabled: ${_restreamService.isEnabled}');
        debugPrint(
          '  - Restream configured: ${_restreamService.isConfigured()}',
        );
        debugPrint(
          '  - Service state before RTMP: streaming=${_liveStreamingService.isStreaming}, joined=${_liveStreamingService.isChannelJoined}',
        );

        await _liveStreamingService.startRtmpPush(
          rtmpUrl: _restreamService.rtmpUrl!,
          streamKey: _restreamService.streamKey!,
        );
        _restreamService.setConnected(true);
        debugPrint('Manager: Step 4 complete - RTMP push started');
      } else {
        debugPrint('Manager: Skipping RTMP (Restream not enabled/configured)');
      }

      debugPrint('Manager: Live streaming started successfully');

      // Initialize comment manager for host
      if (_liveStreamingService.currentLiveId != null) {
        await _commentManager.initializeForLive(
          _liveStreamingService.currentLiveId.toString(),
          socialMediaLiveId: _liveStreamingService.currentLiveId!,
        );
      }

      onSuccess?.call();
      return true;
    } catch (e) {
      final error = 'Failed to start live streaming: $e';
      debugPrint('Manager: EXCEPTION caught - $error');
      onError?.call(error);
      return false;
    }
  }

  /// Stop live streaming
  Future<void> stopLiveStreaming({
    LiveEndReason reason = LiveEndReason.hostManualEnd,
  }) async {
    try {
      // Stop RTMP push if active
      if (_restreamService.isConnected && _restreamService.isConfigured()) {
        await _liveStreamingService.stopRtmpPush(
          rtmpUrl: _restreamService.rtmpUrl!,
          streamKey: _restreamService.streamKey!,
        );
        _restreamService.setConnected(false);
      }

      // Stop Agora streaming
      await _liveStreamingService.endLiveSession(reason);

      // Clear comments for host
      // await _commentManager.clearComments();

      debugPrint('Live streaming stopped successfully');
    } catch (e) {
      debugPrint('Failed to stop live streaming: $e');
    }
  }

  /// Switch camera for live streaming
  Future<void> switchCamera() async {
    try {
      await _liveStreamingService.switchCamera();
    } catch (e) {
      debugPrint('Failed to switch camera: $e');
    }
  }

  /// Clean up live streaming resources
  /// Note: Uses reset() instead of dispose() because LiveStreamingService is a singleton
  Future<void> dispose() async {
    try {
      if (_liveStreamingService.isInitialized) {
        await _liveStreamingService.reset();
      }
    } catch (e) {
      debugPrint('Failed to reset live streaming: $e');
    }
    // CommentManager subscribes to the LiveSocketService singleton's
    // comment/like/gift streams (see initializeForLive); without disposing
    // it here those subscriptions outlive this manager.
    _commentManager.dispose();
  }
}
