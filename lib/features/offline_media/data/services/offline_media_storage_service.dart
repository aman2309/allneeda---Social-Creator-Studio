import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import '../models/offline_media_item.dart';

/// Service to save and manage media for offline viewing.
/// Media files are stored in app documents directory.
class OfflineMediaStorageService {
  OfflineMediaStorageService._();
  static final OfflineMediaStorageService instance =
      OfflineMediaStorageService._();

  static const String _metadataFileName = 'offline_media_metadata.json';
  static const String _offlineMediaDir = 'offline_media';

  Directory? _offlineDir;

  Future<Directory> get _offlineDirectory async {
    if (_offlineDir != null && await _offlineDir!.exists()) {
      return _offlineDir!;
    }
    final appDocDir = await getApplicationDocumentsDirectory();
    _offlineDir = Directory('${appDocDir.path}/$_offlineMediaDir');
    if (!await _offlineDir!.exists()) {
      await _offlineDir!.create(recursive: true);
    }
    return _offlineDir!;
  }

  Future<File> get _metadataFile async {
    final dir = await _offlineDirectory;
    return File('${dir.path}/$_metadataFileName');
  }

  Future<List<OfflineMediaItem>> _loadMetadata() async {
    try {
      final file = await _metadataFile;
      if (!await file.exists()) return [];
      final content = await file.readAsString();
      final list = jsonDecode(content) as List<dynamic>?;
      if (list == null) return [];
      return list
          .map((e) => OfflineMediaItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> _saveMetadata(List<OfflineMediaItem> items) async {
    final file = await _metadataFile;
    final jsonList = items.map((e) => e.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
  }

  /// Check if a post is already saved for offline
  Future<bool> isSavedForOffline(int realPostId) async {
    final items = await _loadMetadata();
    return items.any((e) => e.realPostId == realPostId);
  }

  /// Save media for offline viewing. Returns the saved item or null on failure.
  ///
  /// If [localFilePath] is provided and exists (e.g. the media was already
  /// downloaded elsewhere, such as the gallery-download flow), that file is
  /// registered directly instead of downloading [mediaUrl] again.
  Future<OfflineMediaItem?> saveForOffline({
    required int realPostId,
    required bool isVideo,
    required String mediaUrl,
    required String thumbnailUrl,
    required String title,
    required String creatorName,
    required int viewCount,
    int? durationSeconds,
    String? localFilePath,
  }) async {
    try {
      final items = await _loadMetadata();
      if (items.any((e) => e.realPostId == realPostId)) {
        return null; // Already saved
      }

      String filePath;
      if (localFilePath != null && await File(localFilePath).exists()) {
        filePath = localFilePath;
      } else {
        final dir = await _offlineDirectory;
        final extension = isVideo
            ? (mediaUrl.contains('.mp4')
                  ? '.mp4'
                  : (mediaUrl.contains('.mov') ? '.mov' : '.mp4'))
            : (mediaUrl.contains('.jpg') || mediaUrl.contains('.jpeg')
                  ? '.jpg'
                  : (mediaUrl.contains('.png') ? '.png' : '.jpg'));
        final fileName =
            'offline_${realPostId}_${DateTime.now().millisecondsSinceEpoch}$extension';
        filePath = '${dir.path}/$fileName';

        final dio = Dio();
        await dio.download(mediaUrl, filePath);

        final file = File(filePath);
        if (!await file.exists()) return null;
      }

      final item = OfflineMediaItem(
        id: 'offline_$realPostId',
        realPostId: realPostId,
        mediaType: isVideo ? OfflineMediaType.video : OfflineMediaType.image,
        localPath: filePath,
        thumbnailUrl: thumbnailUrl,
        title: title,
        creatorName: creatorName,
        viewCount: viewCount,
        savedAt: DateTime.now(),
        durationSeconds: durationSeconds,
      );

      items.add(item);
      await _saveMetadata(items);
      return item;
    } catch (e) {
      return null;
    }
  }

  /// Remove media from offline storage
  Future<bool> removeFromOffline(String id) async {
    try {
      final items = await _loadMetadata();
      final index = items.indexWhere((e) => e.id == id);
      if (index < 0) return false;

      final item = items.removeAt(index);
      final file = File(item.localPath);
      if (await file.exists()) {
        await file.delete();
      }
      await _saveMetadata(items);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Remove by realPostId
  Future<bool> removeByRealPostId(int realPostId) async {
    final items = await _loadMetadata();
    try {
      final item = items.firstWhere((e) => e.realPostId == realPostId);
      return removeFromOffline(item.id);
    } catch (_) {
      return false;
    }
  }

  /// Get all offline media items
  Future<List<OfflineMediaItem>> getAllOfflineMedia() async {
    final items = await _loadMetadata();
    // Filter out items whose files no longer exist
    final valid = <OfflineMediaItem>[];
    for (final item in items) {
      if (await File(item.localPath).exists()) {
        valid.add(item);
      }
    }
    if (valid.length != items.length) {
      await _saveMetadata(valid);
    }
    return valid..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }
}
