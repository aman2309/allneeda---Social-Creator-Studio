import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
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
  static Future<void> _metadataChain = Future.value();
  static const int maxCacheBytes = 400 * 1024 * 1024;
  static const Duration maxCacheAge = Duration(days: 14);
  static const String _metadataFileName = 'feed_video_cache_v2.json';
  static final Set<String> _activePlaybackUrls = {};
  static final Map<String, Timer> _warmTimers = {};

  static void markPlaybackActive(String videoUrl) {
    if (!isNetworkVideoUrl(videoUrl)) return;
    _warmTimers.remove(videoUrl)?.cancel();
    _activePlaybackUrls.add(videoUrl);
  }

  static void markPlaybackInactive(String videoUrl) {
    _activePlaybackUrls.remove(videoUrl);
  }

  /// Disk cache only — returns immediately with stream URL when no cache exists.
  static Future<String> prepareNetworkSource(String videoUrl) {
    final stopwatch = Stopwatch()..start();
    return _prepareFutures.putIfAbsent(videoUrl, () async {
      try {
        // If a post-playback cache write is already fetching this URL, reuse
        // that request instead of opening a second native-player HTTP stream.
        final activeDownload = _downloadFutures[videoUrl];
        if (activeDownload != null) {
          final downloaded = await activeDownload;
          if (downloaded != null) {
            FeedVideoMetrics.cacheLookup(
              videoUrl: videoUrl,
              hit: true,
              elapsed: stopwatch.elapsed,
            );
            return downloaded;
          }
        }
        final source = await resolvePlaybackSource(videoUrl);
        FeedVideoMetrics.cacheLookup(
          videoUrl: videoUrl,
          hit: source != videoUrl,
          elapsed: stopwatch.elapsed,
        );
        return source;
      } finally {
        _prepareFutures.remove(videoUrl);
      }
    });
  }

  /// Background download for the next time this reel is opened.
  static void warmNetworkSource(String videoUrl) {
    if (!isNetworkVideoUrl(videoUrl)) return;
    // Never fetch a second copy while a native player is streaming this URL.
    if (_activePlaybackUrls.contains(videoUrl)) {
      FeedVideoMetrics.event('cache_warm_skipped_active', videoUrl);
      return;
    }
    // Debounce cache writes while the user is rapidly scrolling. If the reel
    // becomes active again, [markPlaybackActive] cancels this timer.
    _warmTimers.remove(videoUrl)?.cancel();
    _warmTimers[videoUrl] = Timer(const Duration(seconds: 3), () {
      _warmTimers.remove(videoUrl);
      if (_activePlaybackUrls.contains(videoUrl)) return;
      unawaited(downloadToCache(videoUrl));
    });
  }

  static Future<String?> remuxToCache(String videoUrl) {
    return _remuxFutures.putIfAbsent(videoUrl, () async {
      try {
        return _enqueueRemux(
          () => remuxNetworkVideoToProgressiveCache(videoUrl),
        );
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

  static Future<T> _withMetadataLock<T>(Future<T> Function() action) async {
    final previous = _metadataChain;
    final gate = Completer<void>();
    _metadataChain = gate.future;
    try {
      await previous;
      return await action();
    } finally {
      if (!gate.isCompleted) gate.complete();
    }
  }

  static Future<File> _metadataFile() async {
    final tempDir = await getTemporaryDirectory();
    return File('${tempDir.path}/$_metadataFileName');
  }

  static Future<Map<String, dynamic>> _readMetadata() async {
    try {
      final file = await _metadataFile();
      if (!await file.exists()) return {};
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  static Future<void> _writeMetadata(Map<String, dynamic> metadata) async {
    final file = await _metadataFile();
    final part = File('${file.path}.part');
    await part.writeAsString(jsonEncode(metadata), flush: true);
    if (await file.exists()) await file.delete();
    await part.rename(file.path);
  }

  static Future<bool> _metadataSaysValid(String videoUrl, File file) async {
    return _withMetadataLock(() async {
      final metadata = await _readMetadata();
      final entry = metadata[videoUrl];
      if (entry is! Map) return false;
      final size = entry['size'];
      final touchedAt = DateTime.tryParse(entry['touchedAt']?.toString() ?? '');
      final expired =
          touchedAt == null ||
          DateTime.now().difference(touchedAt) > maxCacheAge;
      final invalidSize =
          size is! int || !await file.exists() || await file.length() != size;
      if (expired || invalidSize) {
        metadata.remove(videoUrl);
        if (await file.exists()) {
          try {
            await file.delete();
          } catch (_) {}
        }
        await _writeMetadata(metadata);
        return false;
      }
      entry['touchedAt'] = DateTime.now().toUtc().toIso8601String();
      await _writeMetadata(metadata);
      return true;
    });
  }

  static Future<void> _recordValidFile(String videoUrl, File file) async {
    await _withMetadataLock(() async {
      final metadata = await _readMetadata();
      metadata[videoUrl] = {
        'path': file.path,
        'size': await file.length(),
        'touchedAt': DateTime.now().toUtc().toIso8601String(),
      };
      await _evictLocked(metadata);
      await _writeMetadata(metadata);
    });
  }

  static Future<void> _evictLocked(Map<String, dynamic> metadata) async {
    final entries = <MapEntry<String, Map<dynamic, dynamic>>>[];
    for (final entry in metadata.entries) {
      if (entry.value is Map) {
        entries.add(MapEntry(entry.key, entry.value as Map));
      }
    }
    entries.sort(
      (a, b) => (a.value['touchedAt']?.toString() ?? '').compareTo(
        b.value['touchedAt']?.toString() ?? '',
      ),
    );
    var total = entries.fold<int>(
      0,
      (sum, entry) => sum + ((entry.value['size'] as num?)?.toInt() ?? 0),
    );
    final cutoff = DateTime.now().subtract(maxCacheAge);
    for (final entry in entries) {
      final touched = DateTime.tryParse(
        entry.value['touchedAt']?.toString() ?? '',
      );
      if (total <= maxCacheBytes &&
          touched != null &&
          !touched.isBefore(cutoff)) {
        continue;
      }
      final path = entry.value['path']?.toString();
      final size = (entry.value['size'] as num?)?.toInt() ?? 0;
      if (path != null) {
        final file = File(path);
        if (await file.exists()) {
          try {
            await file.delete();
          } catch (_) {}
        }
      }
      metadata.remove(entry.key);
      total -= size;
      FeedVideoMetrics.event('cache_evicted', entry.key);
    }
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

  static Future<String?> _enqueueRemux(Future<String?> Function() remux) async {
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
    final request = await client.getUrl(Uri.parse(videoUrl)).timeout(timeout);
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
  final cacheKey = sha256.convert(utf8.encode(videoUrl)).toString();
  return '${tempDir.path}/feed_remux_$cacheKey.mp4';
}

Future<String> _downloadCachePath(String videoUrl) async {
  final tempDir = await getTemporaryDirectory();
  final cacheKey = sha256.convert(utf8.encode(videoUrl)).toString();
  return '${tempDir.path}/feed_dl_$cacheKey.mp4';
}

Future<bool> _isValidLocalPlaybackFile(File file) async {
  if (!await file.exists()) return false;
  final length = await file.length();
  if (length < 48 * 1024) return false;
  try {
    final session = await FFprobeKit.getMediaInformation(
      file.path,
    ).timeout(const Duration(seconds: 8));
    final info = session.getMediaInformation();
    final seconds = _parseDurationSeconds(info?.getDuration());
    return seconds != null && seconds > 0;
  } catch (_) {
    return false;
  }
}

Future<bool> _isValidRemuxCacheFile(File file) =>
    _isValidLocalPlaybackFile(file);

/// Downloads the full reel to disk for gapless local playback.
Future<String?> downloadNetworkVideoForPlayback(
  String videoUrl, {
  Duration timeout = const Duration(seconds: 35),
}) async {
  if (!isNetworkVideoUrl(videoUrl)) return null;

  final outputPath = await _downloadCachePath(videoUrl);
  final outputFile = File(outputPath);

  if (await FeedVideoSourceCache._metadataSaysValid(videoUrl, outputFile) ||
      await _isValidLocalPlaybackFile(outputFile)) {
    await FeedVideoSourceCache._recordValidFile(videoUrl, outputFile);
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

    final partFile = File('$outputPath.part');
    if (await partFile.exists()) await partFile.delete();
    final sink = partFile.openWrite();
    await response.timeout(timeout).forEach(sink.add).whenComplete(sink.close);

    if (await _isValidLocalPlaybackFile(partFile)) {
      await partFile.rename(outputPath);
      await FeedVideoSourceCache._recordValidFile(videoUrl, outputFile);
      return outputPath;
    }
    if (await partFile.exists()) {
      await partFile.delete();
    }
  } catch (e) {
    debugPrint('downloadNetworkVideoForPlayback failed: $e');
    final partFile = File('$outputPath.part');
    if (await partFile.exists()) {
      try {
        await partFile.delete();
      } catch (_) {}
    }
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
  if (await FeedVideoSourceCache._metadataSaysValid(videoUrl, downloadFile) ||
      (await downloadFile.exists() &&
          await _isValidLocalPlaybackFile(downloadFile))) {
    await FeedVideoSourceCache._recordValidFile(videoUrl, downloadFile);
    return downloadPath;
  }

  return videoUrl;
}

class FeedVideoMetrics {
  FeedVideoMetrics._();

  /// Production analytics can register a sink without coupling this utility to
  /// a specific analytics SDK.
  static void Function(Map<String, Object?> metric)? reporter;

  static void event(
    String name,
    String videoUrl, [
    Map<String, Object?> data = const {},
  ]) {
    final metric = <String, Object?>{
      'metric': 'feed_video',
      'event': name,
      'urlHash': sha256
          .convert(utf8.encode(videoUrl))
          .toString()
          .substring(0, 12),
      ...data,
    };
    reporter?.call(metric);
    if (kDebugMode) debugPrint(jsonEncode(metric));
  }

  static void cacheLookup({
    required String videoUrl,
    required bool hit,
    required Duration elapsed,
  }) {
    event('cache_lookup', videoUrl, {
      'hit': hit,
      'elapsedMs': elapsed.inMilliseconds,
    });
  }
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
    final session = await FFprobeKit.getMediaInformation(
      videoUrl,
    ).timeout(timeout);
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
    return playbackStartPosition + DateTime.now().difference(playbackStartedAt);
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
