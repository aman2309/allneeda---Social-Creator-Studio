import 'dart:async';
import 'dart:io';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

bool isNetworkVideoUrl(String url) =>
    url.startsWith('http://') || url.startsWith('https://');

/// Deduplicates prepare/remux work and runs remux one-at-a-time to avoid stalls.
class FeedVideoSourceCache {
  FeedVideoSourceCache._();

  static final Map<String, Future<String>> _prepareFutures = {};
  static final Map<String, Future<String?>> _remuxFutures = {};
  static final Map<String, Future<String?>> _downloadFutures = {};
  static Future<void> _remuxChain = Future.value();
  static Future<void> _downloadChain = Future.value();

  /// Disk cache only — returns immediately with stream URL when no cache exists.
  static Future<String> prepareNetworkSource(String videoUrl) {
    return _prepareFutures.putIfAbsent(videoUrl, () async {
      try {
        return resolvePlaybackSource(videoUrl);
      } finally {
        _prepareFutures.remove(videoUrl);
      }
    });
  }

  /// Background download for the next time this reel is opened.
  static void warmNetworkSource(String videoUrl) {
    if (!isNetworkVideoUrl(videoUrl)) return;
    unawaited(downloadToCache(videoUrl));
  }

  static Future<String?> remuxToCache(String videoUrl) {
    return _remuxFutures.putIfAbsent(videoUrl, () async {
      try {
        return _enqueueRemux(() => remuxNetworkVideoToProgressiveCache(videoUrl));
      } finally {
        _remuxFutures.remove(videoUrl);
      }
    });
  }

  static Future<String?> downloadToCache(String videoUrl) {
    return _downloadFutures.putIfAbsent(videoUrl, () async {
      try {
        return _enqueueDownload(
          () => downloadNetworkVideoForPlayback(videoUrl),
        );
      } finally {
        _downloadFutures.remove(videoUrl);
      }
    });
  }

  /// One download at a time — parallel full-video fetches exhaust heap on Android.
  static Future<String?> _enqueueDownload(
    Future<String?> Function() download,
  ) async {
    final previous = _downloadChain;
    final gate = Completer<void>();
    _downloadChain = gate.future;
    try {
      await previous;
      return await download();
    } finally {
      if (!gate.isCompleted) gate.complete();
    }
  }

  static Future<String?> _enqueueRemux(
    Future<String?> Function() remux,
  ) async {
    final previous = _remuxChain;
    final gate = Completer<void>();
    _remuxChain = gate.future;
    try {
      await previous;
      return await remux();
    } finally {
      if (!gate.isCompleted) gate.complete();
    }
  }
}

/// Detects CMAF / fragmented MP4 (`mvex` in `moov`) via a small Range request.
Future<bool> isFragmentedMp4NetworkUrl(
  String videoUrl, {
  Duration timeout = const Duration(seconds: 8),
}) async {
  if (!isNetworkVideoUrl(videoUrl)) return false;

  final client = HttpClient();
  try {
    final request = await client
        .getUrl(Uri.parse(videoUrl))
        .timeout(timeout);
    request.headers.set(HttpHeaders.rangeHeader, 'bytes=0-262143');
    final response = await request.close().timeout(timeout);
    if (response.statusCode != 206 && response.statusCode != 200) {
      return false;
    }
    final bytes = await consolidateHttpClientResponseBytes(response);
    return _containsFourCc(bytes, 'mvex');
  } catch (e) {
    debugPrint('isFragmentedMp4NetworkUrl failed for $videoUrl: $e');
    return false;
  } finally {
    client.close(force: true);
  }
}

Future<String> _remuxCachePath(String videoUrl) async {
  final tempDir = await getTemporaryDirectory();
  final cacheKey = videoUrl.hashCode.abs().toRadixString(16);
  return '${tempDir.path}/feed_remux_$cacheKey.mp4';
}

Future<String> _downloadCachePath(String videoUrl) async {
  final tempDir = await getTemporaryDirectory();
  final cacheKey = videoUrl.hashCode.abs().toRadixString(16);
  return '${tempDir.path}/feed_dl_$cacheKey.mp4';
}

Future<bool> _isValidLocalPlaybackFile(File file) async {
  if (!await file.exists()) return false;
  final length = await file.length();
  if (length < 48 * 1024) return false;
  try {
    final session = await FFprobeKit.getMediaInformation(file.path).timeout(
      const Duration(seconds: 8),
    );
    final info = session.getMediaInformation();
    final seconds = _parseDurationSeconds(info?.getDuration());
    return seconds != null && seconds > 0;
  } catch (_) {
    return false;
  }
}

Future<bool> _isValidRemuxCacheFile(File file) => _isValidLocalPlaybackFile(file);

/// Downloads the full reel to disk for gapless local playback.
Future<String?> downloadNetworkVideoForPlayback(
  String videoUrl, {
  Duration timeout = const Duration(seconds: 35),
}) async {
  if (!isNetworkVideoUrl(videoUrl)) return null;

  final outputPath = await _downloadCachePath(videoUrl);
  final outputFile = File(outputPath);

  if (await _isValidLocalPlaybackFile(outputFile)) {
    return outputPath;
  }
  if (await outputFile.exists()) {
    await outputFile.delete();
  }

  final client = HttpClient();
  try {
    final request = await client
        .getUrl(Uri.parse(videoUrl))
        .timeout(const Duration(seconds: 12));
    final response = await request.close().timeout(timeout);
    if (response.statusCode != 200 && response.statusCode != 206) {
      return null;
    }

    final sink = outputFile.openWrite();
    await response
        .timeout(timeout)
        .forEach(sink.add)
        .whenComplete(sink.close);

    if (await _isValidLocalPlaybackFile(outputFile)) {
      return outputPath;
    }
    if (await outputFile.exists()) {
      await outputFile.delete();
    }
  } catch (e) {
    debugPrint('downloadNetworkVideoForPlayback failed: $e');
    if (await outputFile.exists()) {
      try {
        await outputFile.delete();
      } catch (_) {}
    }
  } finally {
    client.close(force: true);
  }
  return null;
}

/// Remuxes streamed fMP4 into a progressive MP4 cached on device (stream copy).
Future<String?> remuxNetworkVideoToProgressiveCache(
  String videoUrl, {
  Duration timeout = const Duration(seconds: 90),
}) async {
  if (!isNetworkVideoUrl(videoUrl)) return null;

  final outputPath = await _remuxCachePath(videoUrl);
  final outputFile = File(outputPath);

  try {
    if (await _isValidRemuxCacheFile(outputFile)) {
      return outputPath;
    }
    if (await outputFile.exists()) {
      await outputFile.delete();
    }

    final session = await FFmpegKit.executeWithArguments([
      '-y',
      '-i',
      videoUrl,
      '-c',
      'copy',
      '-movflags',
      '+faststart',
      outputPath,
    ]).timeout(timeout);

    final returnCode = await session.getReturnCode();
    if (ReturnCode.isSuccess(returnCode) &&
        await _isValidRemuxCacheFile(outputFile)) {
      return outputPath;
    }
    if (await outputFile.exists()) {
      await outputFile.delete();
    }
  } catch (e, stack) {
    debugPrint(
      'remuxNetworkVideoToProgressiveCache failed for $videoUrl: $e\n$stack',
    );
    if (await outputFile.exists()) {
      try {
        await outputFile.delete();
      } catch (_) {}
    }
  }
  return null;
}

/// Uses a local cache file when one already exists; otherwise streams from URL.
Future<String> resolvePlaybackSource(String videoUrl) async {
  if (!isNetworkVideoUrl(videoUrl)) return videoUrl;

  final remuxPath = await _remuxCachePath(videoUrl);
  final remuxFile = File(remuxPath);
  if (await remuxFile.exists() && await _isValidRemuxCacheFile(remuxFile)) {
    return remuxPath;
  }

  final downloadPath = await _downloadCachePath(videoUrl);
  final downloadFile = File(downloadPath);
  if (await downloadFile.exists() &&
      await _isValidLocalPlaybackFile(downloadFile)) {
    return downloadPath;
  }

  return videoUrl;
}

@Deprecated('Use resolvePlaybackSource')
Future<String> prepareNetworkFeedVideoSource(String videoUrl) =>
    resolvePlaybackSource(videoUrl);

/// Reads duration via FFprobe — required for fragmented MP4 (fMP4) reels whose
/// `mvhd` atom reports 0 while [video_player] cannot resolve total length.
Future<Duration?> probeNetworkVideoDuration(
  String videoUrl, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  if (!isNetworkVideoUrl(videoUrl)) return null;

  try {
    final session = await FFprobeKit.getMediaInformation(videoUrl).timeout(
      timeout,
    );
    final info = session.getMediaInformation();
    if (info == null) return null;

    var seconds = _parseDurationSeconds(info.getDuration());
    if (seconds == null || seconds <= 0) {
      seconds = info.getNumberFormatProperty('duration')?.toDouble();
    }
    if (seconds == null || seconds <= 0) {
      seconds = _parseDurationSeconds(info.getStringFormatProperty('duration'));
    }

    if (seconds != null && seconds > 0) {
      return Duration(milliseconds: (seconds * 1000).round());
    }
  } catch (e, stack) {
    debugPrint('probeNetworkVideoDuration failed for $videoUrl: $e\n$stack');
  }
  return null;
}

/// Resolves a reliable duration for [controller] when [VideoPlayerController]
/// reports [Duration.zero] after [VideoPlayerController.initialize] (common for
/// some streamed MP4 encodings on Android/iOS).
Future<Duration?> resolveVideoPlayerDuration(
  VideoPlayerController controller, {
  Duration pollTimeout = const Duration(seconds: 3),
}) async {
  Duration? readReported() {
    final duration = controller.value.duration;
    return duration.inMilliseconds > 0 ? duration : null;
  }

  var resolved = readReported();
  if (resolved != null) return resolved;

  final startPosition = controller.value.position;
  try {
    await controller.seekTo(const Duration(milliseconds: 100));
    await Future<void>.delayed(const Duration(milliseconds: 150));
    resolved = readReported();
    if (resolved != null) {
      await controller.seekTo(startPosition);
      return resolved;
    }

    // Seeking near the end often forces the platform to expose total length.
    await controller.seekTo(const Duration(hours: 1));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final endPosition = controller.value.position;
    if (endPosition.inMilliseconds > 0) {
      resolved = endPosition;
    }
    await controller.seekTo(startPosition);
    if (resolved != null) return resolved;
  } catch (_) {
    try {
      await controller.seekTo(startPosition);
    } catch (_) {}
  }

  final deadline = DateTime.now().add(pollTimeout);
  while (DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    resolved = readReported();
    if (resolved != null) return resolved;
  }
  return null;
}

/// Resolves duration without seeking the active player (avoids mid-playback stalls).
Future<Duration?> resolveFeedVideoDuration({
  required VideoPlayerController controller,
  String? videoUrl,
  Future<Duration?>? networkProbeFuture,
}) async {
  final reported = controller.value.duration;
  if (reported.inMilliseconds > 0) return reported;

  if (videoUrl != null && isNetworkVideoUrl(videoUrl)) {
    if (networkProbeFuture != null) {
      final probed = await networkProbeFuture;
      if (probed != null && probed.inMilliseconds > 0) return probed;
    }
    return probeNetworkVideoDuration(
      videoUrl,
      timeout: const Duration(seconds: 8),
    );
  }
  return null;
}

/// Prefer the controller's live duration; fall back to [resolvedDuration].
Duration effectiveVideoDuration(
  VideoPlayerController controller,
  Duration? resolvedDuration,
) {
  final reported = controller.value.duration;
  if (reported.inMilliseconds > 0) return reported;
  if (resolvedDuration != null && resolvedDuration.inMilliseconds > 0) {
    return resolvedDuration;
  }
  return Duration.zero;
}

/// Position with a clock fallback when fragmented MP4 reports 0 while playing.
Duration effectiveVideoPosition({
  required VideoPlayerController controller,
  DateTime? playbackStartedAt,
  Duration playbackStartPosition = Duration.zero,
}) {
  final reported = controller.value.position;
  if (reported.inMilliseconds > 0) return reported;

  if (controller.value.isPlaying && playbackStartedAt != null) {
    return playbackStartPosition +
        DateTime.now().difference(playbackStartedAt);
  }
  return reported;
}

bool _containsFourCc(List<int> bytes, String fourCc) {
  final pattern = fourCc.codeUnits;
  for (var i = 0; i <= bytes.length - 4; i++) {
    if (bytes[i] == pattern[0] &&
        bytes[i + 1] == pattern[1] &&
        bytes[i + 2] == pattern[2] &&
        bytes[i + 3] == pattern[3]) {
      return true;
    }
  }
  return false;
}

double? _parseDurationSeconds(String? raw) {
  if (raw == null || raw.isEmpty) return null;

  final direct = double.tryParse(raw);
  if (direct != null && direct > 0) return direct;

  final parts = raw.split(':');
  if (parts.isEmpty) return null;

  try {
    if (parts.length == 3) {
      final hours = double.parse(parts[0]);
      final minutes = double.parse(parts[1]);
      final seconds = double.parse(parts[2]);
      final total = hours * 3600 + minutes * 60 + seconds;
      return total > 0 ? total : null;
    }
    if (parts.length == 2) {
      final minutes = double.parse(parts[0]);
      final seconds = double.parse(parts[1]);
      final total = minutes * 60 + seconds;
      return total > 0 ? total : null;
    }
  } catch (_) {
    return null;
  }
  return null;
}
