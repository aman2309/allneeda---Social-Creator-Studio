import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/api_endpoints.dart';

/// Polls the backend every 3 seconds for a live session's audience count.
///
/// Extracted out of `LiveStreamingService` (host Agora service), which
/// previously carried this logic inline. Reads the current live/Mongo id
/// via callbacks (rather than a snapshot) so it always follows whatever the
/// host service's active session id is at poll time, matching the original
/// inline behavior.
class AudienceCountPoller {
  AudienceCountPoller({required Dio dio}) : _dio = dio;

  final Dio _dio;
  Timer? _timer;
  int _count = 0;

  /// Bumped on every start()/stop(). A fetch that resolves after stop() (or
  /// after a later start() for a different session) carries a stale
  /// generation and its result is discarded instead of resurrecting a
  /// stale count via `onCountChanged`.
  int _generation = 0;

  int get count => _count;

  void start({
    required int? Function() liveId,
    required String? Function() liveMongoId,
    required void Function(int count) onCountChanged,
  }) {
    if (liveId() == null) {
      debugPrint(
        'AudienceCountPoller: No live ID available for audience count polling',
      );
      return;
    }

    _timer?.cancel();
    final generation = ++_generation;
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      await _fetch(
        generation: generation,
        liveId: liveId(),
        liveMongoId: liveMongoId(),
        onCountChanged: onCountChanged,
      );
    });

    // Fetch initial audience count
    unawaited(
      _fetch(
        generation: generation,
        liveId: liveId(),
        liveMongoId: liveMongoId(),
        onCountChanged: onCountChanged,
      ),
    );
    debugPrint('AudienceCountPoller: Started audience count polling');
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _count = 0;
    _generation++;
    debugPrint('AudienceCountPoller: Stopped audience count polling');
  }

  /// Suspends polling without resetting [count]/generation, so nothing is
  /// lost across a background/foreground cycle. Use this (not [stop]) when
  /// the app is backgrounded but the Live session itself is still active —
  /// [stop] is for when polling should end along with the session.
  void pause() {
    _timer?.cancel();
    _timer = null;
    debugPrint('AudienceCountPoller: Paused (backgrounded)');
  }

  /// Resumes polling at the same cadence after [pause]. No-op if a poll is
  /// already running (avoids stacking a second periodic timer if called
  /// more than once, e.g. from repeated background/foreground cycles).
  void resume({
    required int? Function() liveId,
    required String? Function() liveMongoId,
    required void Function(int count) onCountChanged,
  }) {
    if (_timer != null) return;
    if (liveId() == null && liveMongoId() == null) return;
    start(
      liveId: liveId,
      liveMongoId: liveMongoId,
      onCountChanged: onCountChanged,
    );
    debugPrint('AudienceCountPoller: Resumed');
  }

  /// Fetch audience count from API.
  /// Tries Mongo ID first (backend may use Mongo _id for getById), then numeric ID.
  Future<void> _fetch({
    required int generation,
    required int? liveId,
    required String? liveMongoId,
    required void Function(int count) onCountChanged,
  }) async {
    if (liveId == null && liveMongoId == null) return;

    try {
      final url = liveMongoId != null && liveMongoId.isNotEmpty
          ? ApiEndpoints.getSocialMediaLiveByMongoId(liveMongoId)
          : ApiEndpoints.getSocialMediaLiveById(liveId!);
      final response = await _dio.get(url);
      if (generation != _generation) return;

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        final joinedUser = data['joinedUser'];
        int newCount;
        if (joinedUser is List) {
          newCount = joinedUser.length;
        } else {
          final v =
              data['joinedUserCount'] ??
              data['audienceCount'] ??
              data['audience_count'] ??
              data['viewerCount'] ??
              0;
          newCount = v is int ? v : (v is num ? v.toInt() : 0);
        }

        if (newCount != _count) {
          _count = newCount;
          onCountChanged(_count);
          debugPrint('AudienceCountPoller: Audience count updated to $_count');
        }
      }
    } catch (e) {
      debugPrint('AudienceCountPoller: Failed to fetch audience count: $e');
    }
  }
}
