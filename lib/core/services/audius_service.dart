import 'package:dio/dio.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart';

/// Service for fetching music from Audius API
class AudiusService {
  AudiusService._();

  static final AudiusService _instance = AudiusService._();
  static AudiusService get instance => _instance;

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.audius.co',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  /// Fetch trending tracks from Audius API
  Future<List<Song>> getTrendingTracks({
    int limit = 50,
    String time = 'week',
    String appName = 'xtromate_music',
  }) async {
    try {
      final response = await _dio.get(
        '/v1/tracks/trending',
        queryParameters: {'limit': limit, 'time': time, 'app_name': appName},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['data'] != null) {
          final List<dynamic> tracksJson = data['data'];
          return tracksJson.map((trackJson) {
            return _mapTrackToSong(trackJson);
          }).toList();
        }
      }
      return [];
    } catch (e) {
      // Return empty list on error
      return [];
    }
  }

  /// Search tracks from Audius API
  Future<List<Song>> searchTracks({
    required String query,
    int limit = 10,
    String appName = 'AMANI',
  }) async {
    try {
      // Use discovery provider endpoint for search
      final response = await _dio.get(
        'https://discoveryprovider2.audius.co/v1/tracks/search',
        queryParameters: {'query': query, 'limit': limit, 'app_name': appName},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data is Map<String, dynamic> && data['data'] != null) {
          final List<dynamic> tracksJson = data['data'];
          return tracksJson.map((trackJson) {
            return _mapTrackToSong(trackJson);
          }).toList();
        }
      }
      return [];
    } catch (e) {
      // Return empty list on error
      return [];
    }
  }

  /// Get stream URL for a track
  String getStreamUrl(String trackId, {String appName = 'amani'}) {
    return 'https://api.audius.co/v1/tracks/$trackId/stream?app_name=$appName';
  }

  /// Map Audius track JSON to Song model
  Song _mapTrackToSong(Map<String, dynamic> trackJson) {
    final title = trackJson['title'] ?? 'Unknown Track';
    final trackId = trackJson['id'] ?? '';

    // Get artwork URL (prefer 480x480, fallback to 150x150, then 1000x1000)
    String? artworkUrl;
    if (trackJson['artwork'] != null) {
      final artwork = trackJson['artwork'] as Map<String, dynamic>?;
      artworkUrl =
          artwork?['480x480'] ?? artwork?['150x150'] ?? artwork?['1000x1000'];
    }

    // Get stream URL - prefer from API response, fallback to generated URL
    String? streamUrl;
    if (trackJson['stream'] != null && trackJson['stream'] is Map) {
      final stream = trackJson['stream'] as Map<String, dynamic>;
      streamUrl = stream['url'] as String?;
    }

    // Fallback to generated stream URL if not provided in response
    if (streamUrl == null || streamUrl.isEmpty) {
      streamUrl = trackId.isNotEmpty ? getStreamUrl(trackId) : null;
    }

    // Create Song with network image URL
    return Song(
      title: title,
      albumArtUrl: artworkUrl,
      albumArtPath: artworkUrl ?? '', // For backward compatibility
      albumArtOverlayPath: '', // Not needed for network images
      trackId: trackId,
      artistName: trackJson['user']?['name'] ?? trackJson['user']?['handle'],
      duration: trackJson['duration'],
      permalink: trackJson['permalink'],
      streamUrl: streamUrl,
    );
  }
}
