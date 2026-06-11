import 'package:flutter/material.dart';

/// Shared helpers for recorded voice / audio posts across feed, profile, and stories.
class AudioPostUtils {
  AudioPostUtils._();

  static const Color defaultBackgroundColor = Color(0xFFFF8383);

  /// Whether [value] is a hex color (#RRGGBB, #AARRGGBB, or RRGGBB without #).
  static bool isHexBackgroundColor(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.startsWith('#')) {
      final hex = trimmed.substring(1);
      return RegExp(r'^[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?$').hasMatch(hex);
    }
    return RegExp(r'^[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?$').hasMatch(trimmed);
  }

  /// Normalizes to #RRGGBB for parsing, or null if not a hex color.
  static String? normalizeHexColor(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('#')) {
      final hex = trimmed.substring(1);
      if (RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(hex)) return '#$hex';
      if (RegExp(r'^[0-9A-Fa-f]{8}$').hasMatch(hex)) {
        return '#${hex.substring(2)}';
      }
      return null;
    }
    if (RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(trimmed)) return '#$trimmed';
    if (RegExp(r'^[0-9A-Fa-f]{8}$').hasMatch(trimmed)) {
      return '#${trimmed.substring(2)}';
    }
    return null;
  }

  static Color parseBackgroundColor(String? value) {
    final normalized = normalizeHexColor(value);
    if (normalized == null) return defaultBackgroundColor;
    try {
      final hex = normalized.replaceFirst('#', '');
      final intValue = int.parse('FF$hex', radix: 16);
      return Color(intValue);
    } catch (_) {
      return defaultBackgroundColor;
    }
  }

  /// Parses background hex from API — checks several keys the backend may use.
  static String? parseBackgroundHexFromJson(Map<String, dynamic> json) {
    final candidates = [
      json['SongImage'],
      json['songImage'],
      json['audioBg'],
      json['audio_bg'],
      json['AudioBg'],
      json['moodBackground'],
      json['mood_background'],
      json['MoodBackground'],
      json['backgroundColor'],
      json['background_color'],
    ];
    for (final raw in candidates) {
      if (raw is String && isHexBackgroundColor(raw)) {
        return normalizeHexColor(raw) ?? raw.trim();
      }
    }
    return null;
  }

  /// Resolves [songImage] for reels — keeps hex for audio posts, album art for music posts.
  static String? resolveSongImageFromJson(Map<String, dynamic> json) {
    final hex = parseBackgroundHexFromJson(json);
    if (hex != null) return hex;

    final raw = (json['SongImage'] ?? json['songImage']) as String?;
    final songs = json['Songs'] as String?;
    final postType = (json['PostType'] ?? json['post_type']) as String?;
    final videoList = json['VideoUrl'] as List<dynamic>?;
    final imageList = json['image'] as List<dynamic>?;
    final isAudio = isAudioPost(
      postType: postType,
      songs: songs,
      videoUrls: videoList?.map((e) => e.toString()).toList() ?? const [],
      imageUrls: imageList?.map((e) => e.toString()).toList() ?? const [],
    );

    if (isAudio) {
      // Audio posts must not use album-art URLs as background color.
      if (raw != null && isHexBackgroundColor(raw)) {
        return normalizeHexColor(raw) ?? raw.trim();
      }
      return null;
    }

    return raw;
  }

  static bool isLikelyUploadedAudioUrl(String? value) {
    if (value == null) return false;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.startsWith('/') || trimmed.startsWith('file://')) return true;
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      return false;
    }
    final lower = trimmed.toLowerCase();
    const voiceExtensions = [
      '.m4a',
      '.mp3',
      '.aac',
      '.wav',
      '.ogg',
      '.webm',
    ];
    if (voiceExtensions.any(lower.contains)) return true;
    return lower.contains('/audio') ||
        lower.contains('audio_') ||
        lower.contains('voice_');
  }

  /// True when [songs] points to a voice file (not a video-only [VideoUrl] post).
  static bool isVoiceMediaUrl(String? songs) {
    if (!isLikelyUploadedAudioUrl(songs)) return false;
    final lower = songs!.trim().toLowerCase();
    if (lower.contains('.m4a') ||
        lower.contains('.mp3') ||
        lower.contains('.aac') ||
        lower.contains('.wav') ||
        lower.contains('.ogg') ||
        lower.contains('.webm')) {
      return true;
    }
    return lower.contains('/audio') ||
        lower.contains('audio_') ||
        lower.contains('voice_');
  }

  /// Detects recorded audio posts from API fields (feed, profile, detail).
  static bool isAudioPost({
    String? songImage,
    String? postType,
    String? songs,
    List<String> videoUrls = const [],
    List<String> imageUrls = const [],
  }) {
    final type = postType?.trim().toLowerCase();
    if (type == 'audio') return true;
    if (isHexBackgroundColor(songImage)) return true;

    // Voice file URL in Songs is the main signal (feed often omits SongImage hex).
    if (isVoiceMediaUrl(songs)) return true;

    // Legacy: hex background + audio in Songs (any format).
    if (isLikelyUploadedAudioUrl(songs) && isHexBackgroundColor(songImage)) {
      return true;
    }

    // Legacy client: colored background + FFmpeg preview in VideoUrl only.
    if (isHexBackgroundColor(songImage) &&
        imageUrls.isEmpty &&
        videoUrls.isNotEmpty) {
      return true;
    }

    // Audio postType with preview clip in VideoUrl (legacy uploads).
    if (type == 'audio' && videoUrls.isNotEmpty) {
      return true;
    }

    return false;
  }

  static String? resolveAudioPlaybackUrl(String? songs) {
    if (songs == null) return null;
    final trimmed = songs.trim();
    if (trimmed.isEmpty) return null;
    if (isLikelyUploadedAudioUrl(trimmed)) return trimmed;
    return null;
  }

  static List<String> filterNonEmptyMediaUrls(List<String> urls) =>
      urls.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  /// Cover image URL for audio posts (uploaded color card), when present.
  static String? resolveAudioCoverImageUrl({
    String? coverImage,
    List<String> imageUrls = const [],
  }) {
    final cover = coverImage?.trim() ?? '';
    if (cover.isNotEmpty) return cover;
    for (final url in imageUrls) {
      final trimmed = url.trim();
      if (trimmed.isNotEmpty) return trimmed;
    }
    return null;
  }

  /// Profile/feed-safe check using the same fields as [ReelModel].
  static bool isReelAudioPost({
    String? songImage,
    String? postType,
    String? songs,
    List<String> videoUrls = const [],
    List<String> imageUrls = const [],
  }) =>
      isAudioPost(
        songImage: songImage,
        postType: postType,
        songs: songs,
        videoUrls: videoUrls,
        imageUrls: imageUrls,
      );
}
