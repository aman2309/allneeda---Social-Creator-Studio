import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

/// Prepares DeepAR captures for upload (JPEG, bounded size, stable temp path).
class DeepARMediaProcessor {
  DeepARMediaProcessor._();

  static const int _maxSide = 1920;

  /// Converts/resizes capture to JPEG. Returns [source] if processing fails.
  static Future<File> normalizeSnapshotForUpload(File source) async {
    try {
      if (!await source.exists()) {
        debugPrint('DeepARMediaProcessor: source missing at ${source.path}');
        return source;
      }

      final bytes = await source.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        debugPrint('DeepARMediaProcessor: could not decode ${source.path}');
        return await _copyToStableTemp(source);
      }

      var image = decoded;
      if (image.width > _maxSide || image.height > _maxSide) {
        image = image.width >= image.height
            ? img.copyResize(image, width: _maxSide)
            : img.copyResize(image, height: _maxSide);
      }

      final dir = await getTemporaryDirectory();
      final out = File(
        '${dir.path}/deepar_post_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await out.writeAsBytes(img.encodeJpg(image, quality: 90));
      return out;
    } catch (e) {
      debugPrint('DeepARMediaProcessor: normalize failed: $e');
      return await _copyToStableTemp(source);
    }
  }

  static Future<File> _copyToStableTemp(File source) async {
    try {
      final dir = await getTemporaryDirectory();
      final ext = source.path.contains('.')
          ? source.path.split('.').last
          : 'jpg';
      final out = File(
        '${dir.path}/deepar_post_${DateTime.now().millisecondsSinceEpoch}.$ext',
      );
      await out.writeAsBytes(await source.readAsBytes());
      return out;
    } catch (e) {
      debugPrint('DeepARMediaProcessor: copy failed: $e');
      return source;
    }
  }
}
