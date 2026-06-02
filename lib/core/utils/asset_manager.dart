import 'dart:io';

import 'package:flutter/services.dart';

/// Utility class to manage and verify assets
///
/// RULE: We do NOT store Figma URLs or any remote URLs in code.
/// Assets must ALWAYS be downloaded as local files first.
/// This class only helps verify if local assets exist.
class AssetManager {
  AssetManager._();

  /// Check if an asset already exists locally (in file system or bundled)
  static Future<bool> assetExists(String assetPath) async {
    try {
      // Check if file exists on disk (for development)
      final file = File(assetPath);
      if (await file.exists()) {
        return true;
      }
      // Check if asset is bundled in app (for production)
      try {
        await rootBundle.load(assetPath);
        return true;
      } catch (e) {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Verify asset exists and provide helpful error message if not
  static Future<String?> verifyAsset(String assetPath) async {
    final exists = await assetExists(assetPath);
    if (!exists) {
      return 'Asset not found: $assetPath\n'
          'Please ensure:\n'
          '1. Asset file exists in the file system\n'
          '2. Asset path is listed in pubspec.yaml under flutter > assets\n'
          '3. Run "flutter pub get" after adding new assets';
    }
    return null; // Asset exists, no error
  }
}
