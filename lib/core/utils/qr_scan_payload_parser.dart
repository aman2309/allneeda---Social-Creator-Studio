import 'dart:convert';

/// Extracts a user identifier from a scanned QR payload (URL, JSON, or plain id).
class QrScanPayloadParser {
  QrScanPayloadParser._();

  static final RegExp _mongoObjectIdPattern = RegExp(r'^[a-fA-F0-9]{24}$');
  static final RegExp _numericIdPattern = RegExp(r'^\d+$');

  /// Returns a user id string suitable for [UserProfilePage] / getById API, or null.
  static String? parseUserId(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final fromJson = _parseFromJson(trimmed);
    if (fromJson != null) return fromJson;

    final fromUri = _parseFromUri(trimmed);
    if (fromUri != null) return fromUri;

    if (_numericIdPattern.hasMatch(trimmed) ||
        _mongoObjectIdPattern.hasMatch(trimmed)) {
      return trimmed;
    }

    return null;
  }

  static String? _parseFromJson(String trimmed) {
    if (!trimmed.startsWith('{')) return null;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map<String, dynamic>) return null;
      for (final key in ['userId', 'user_id', 'receiverId', 'id']) {
        final value = decoded[key];
        if (value == null) continue;
        final id = value.toString().trim();
        if (id.isNotEmpty) return id;
      }
    } catch (_) {}
    return null;
  }

  static String? _parseFromUri(String trimmed) {
    try {
      final uri = trimmed.contains('://')
          ? Uri.parse(trimmed)
          : Uri.parse('https://$trimmed');

      for (final key in ['userId', 'user_id', 'id']) {
        final q = uri.queryParameters[key];
        if (q != null && q.trim().isNotEmpty) return q.trim();
      }

      final segments = uri.pathSegments
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      // https://api-dev.allneeda.com/profile/410
      final profileIndex = segments.indexWhere(
        (s) => s.toLowerCase() == 'profile',
      );
      if (profileIndex >= 0 && profileIndex + 1 < segments.length) {
        final candidate = segments[profileIndex + 1];
        if (_isValidId(candidate)) return candidate;
      }

      for (var i = 0; i < segments.length; i++) {
        final marker = segments[i].toLowerCase();
        if (marker == 'user' ||
            marker == 'getbyid' ||
            marker == 'qrcode' ||
            marker == 'profile') {
          if (i + 1 < segments.length) {
            final candidate = segments[i + 1];
            if (candidate.toLowerCase() == 'image') continue;
            if (_isValidId(candidate)) return candidate;
          }
        }
      }

      if (segments.isNotEmpty) {
        final last = segments.last;
        if (last.toLowerCase() != 'image' &&
            last.toLowerCase() != 'profile' &&
            _isValidId(last)) {
          return last;
        }
      }
    } catch (_) {}
    return null;
  }

  static bool _isValidId(String value) {
    final id = value.trim();
    if (id.isEmpty) return false;
    return _numericIdPattern.hasMatch(id) || _mongoObjectIdPattern.hasMatch(id);
  }
}
