import 'package:flutter/foundation.dart';

/// Service for managing Restream.io integration
/// This service handles RTMP streaming to Restream for multi-platform broadcasting
class RestreamService extends ChangeNotifier {
  static final RestreamService instance = RestreamService._();
  RestreamService._();

  bool _isEnabled = false;
  bool _isConnected = false;
  String? _rtmpUrl;
  String? _streamKey;
  List<Map<String, dynamic>> _connectedPlatforms = [];

  // Default Restream RTMP ingest URL
  static const String defaultRtmpUrl = 'rtmp://live.restream.io/live';

  bool get isEnabled => _isEnabled;
  bool get isConnected => _isConnected;
  String? get rtmpUrl => _rtmpUrl;
  String? get streamKey => _streamKey;
  List<Map<String, dynamic>> get connectedPlatforms => _connectedPlatforms;

  /// Get list of enabled platform names
  List<String> get enabledPlatformNames {
    return _connectedPlatforms
        .where((p) => p['enabled'] == true)
        .map((p) {
          final platform = p['platform'] as String?;
          final name = p['name'] as String?;
          // If platform is Unknown or empty, use the channel name instead
          if (platform == null || platform == 'Unknown' || platform.isEmpty) {
            return name ?? 'Unknown Platform';
          }
          return platform;
        })
        .toList();
  }

  /// Configure Restream with RTMP credentials
  void configure({
    required bool enabled,
    String? rtmpUrl,
    String? streamKey,
    List<Map<String, dynamic>>? platforms,
  }) {
    _isEnabled = enabled;
    _rtmpUrl = rtmpUrl ?? defaultRtmpUrl;
    _streamKey = streamKey;
    if (platforms != null) {
      _connectedPlatforms = platforms;
    }

    debugPrint('RestreamService: ===== CONFIGURATION UPDATED =====');
    debugPrint('RestreamService: Enabled: $_isEnabled');
    debugPrint('RestreamService: RTMP URL: $_rtmpUrl');
    debugPrint('RestreamService: Stream Key: $_streamKey');
    debugPrint('RestreamService: Full RTMP URL: ${getFullRtmpUrl()}');
    debugPrint('RestreamService: Total Platforms: ${_connectedPlatforms.length}');
    debugPrint('RestreamService: Enabled Platform Names: ${enabledPlatformNames.join(", ")}');
    debugPrint('RestreamService: ===== FULL PLATFORMS DATA =====');
    for (int i = 0; i < _connectedPlatforms.length; i++) {
      debugPrint('RestreamService: Platform[$i]: ${_connectedPlatforms[i]}');
    }
    debugPrint('RestreamService: ================================');

    notifyListeners();
  }

  /// Update connected platforms
  void setPlatforms(List<Map<String, dynamic>> platforms) {
    _connectedPlatforms = platforms;
    debugPrint('RestreamService: Platforms updated - ${enabledPlatformNames.join(", ")}');
    notifyListeners();
  }

  /// Mark streaming as connected
  void setConnected(bool connected) {
    _isConnected = connected;
    debugPrint('RestreamService: Connection status changed to $connected');
    notifyListeners();
  }

  /// Get full RTMP URL with stream key
  String? getFullRtmpUrl() {
    if (_rtmpUrl == null || _streamKey == null) {
      return null;
    }
    return '$_rtmpUrl/$_streamKey';
  }

  /// Validate configuration
  bool isConfigured() {
    return _rtmpUrl != null && _streamKey != null && _streamKey!.isNotEmpty;
  }

  /// Clear configuration
  void clear() {
    _isEnabled = false;
    _isConnected = false;
    _rtmpUrl = null;
    _streamKey = null;
    _connectedPlatforms = [];
    debugPrint('RestreamService: Configuration cleared');
    notifyListeners();
  }

  @override
  void dispose() {
    clear();
    super.dispose();
  }
}
