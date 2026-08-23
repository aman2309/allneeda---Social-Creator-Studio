import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart';

/// Copies local capture files into a stable temp folder so background upload
/// and the optimistic feed preview still find them after navigation.
class PostUploadMediaStore {
  PostUploadMediaStore._();

  static Future<Directory> _uploadDir() async {
    final base = Directory.systemTemp;
    final dir = Directory('${base.path}/post_uploads');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<List<SelectedImage>> persistImages(
    List<SelectedImage> images,
  ) async {
    if (images.isEmpty) return images;

    final dir = await _uploadDir();
    final persisted = <SelectedImage>[];

    for (final image in images) {
      if (image.path.startsWith('http')) {
        persisted.add(image);
        continue;
      }

      final source = File(image.path);
      if (!await source.exists()) {
        debugPrint('PostUploadMediaStore: missing image ${image.path}');
        continue;
      }

      try {
        final ext = _safeImageExtension(image.path);
        final dest = File(
          '${dir.path}/img_${image.id}_${DateTime.now().millisecondsSinceEpoch}.$ext',
        );
        await dest.writeAsBytes(await source.readAsBytes());
        persisted.add(SelectedImage(id: image.id, path: dest.path));
      } catch (e) {
        debugPrint('PostUploadMediaStore: copy image failed: $e');
        persisted.add(image);
      }
    }

    return persisted.isNotEmpty ? persisted : images;
  }

  static Future<List<SelectedVideo>> persistVideos(
    List<SelectedVideo> videos,
  ) async {
    if (videos.isEmpty) return videos;

    final dir = await _uploadDir();
    final persisted = <SelectedVideo>[];

    for (final video in videos) {
      if (video.path.startsWith('http')) {
        persisted.add(video);
        continue;
      }

      final source = File(video.path);
      if (!await source.exists()) {
        debugPrint('PostUploadMediaStore: missing video ${video.path}');
        continue;
      }

      try {
        final ext = video.path.toLowerCase().endsWith('.mov') ? 'mov' : 'mp4';
        final dest = File(
          '${dir.path}/vid_${video.id}_${DateTime.now().millisecondsSinceEpoch}.$ext',
        );
        await dest.writeAsBytes(await source.readAsBytes());
        persisted.add(
          SelectedVideo(
            id: video.id,
            path: dest.path,
            skipCompositedTextOverlay: video.skipCompositedTextOverlay,
          ),
        );
      } catch (e) {
        debugPrint('PostUploadMediaStore: copy video failed: $e');
        persisted.add(video);
      }
    }

    return persisted.isNotEmpty ? persisted : videos;
  }

  static String _safeImageExtension(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'png';
    if (lower.endsWith('.webp')) return 'webp';
    if (lower.endsWith('.jpeg')) return 'jpeg';
    return 'jpg';
  }
}
