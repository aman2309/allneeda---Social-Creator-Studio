import 'dart:io';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Configuration for a single permission requested during onboarding.
class OnboardingPermissionConfig {
  const OnboardingPermissionConfig({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.permission,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Permission permission;
}

/// Catalog of permissions requested during the onboarding permissions step,
/// and helpers to check their aggregate status.
class OnboardingPermissionsCatalog {
  OnboardingPermissionsCatalog._();

  /// Build the list of permissions to request, filtered by platform availability.
  static List<OnboardingPermissionConfig> get permissions {
    final list = <OnboardingPermissionConfig>[
      OnboardingPermissionConfig(
        id: 'camera',
        name: 'Camera',
        description:
            'We need camera access so you can take photos, record videos, and use AR effects.',
        icon: Icons.camera_alt_outlined,
        permission: Permission.camera,
      ),
      OnboardingPermissionConfig(
        id: 'microphone',
        name: 'Microphone',
        description:
            'We need microphone access for video recording, voice messages, and live streaming.',
        icon: Icons.mic_outlined,
        permission: Permission.microphone,
      ),
      OnboardingPermissionConfig(
        id: 'location',
        name: 'Location',
        description:
            'We need your location to show nearby content, tag posts with your location, and improve your experience.',
        icon: Icons.location_on_outlined,
        permission: Permission.locationWhenInUse,
      ),
      OnboardingPermissionConfig(
        id: 'photos',
        name: 'Photos & Media',
        description:
            'We need access to your photos and videos so you can share them in posts and stories.',
        icon: Icons.photo_library_outlined,
        permission: _photosOrStoragePermission,
      ),
      OnboardingPermissionConfig(
        id: 'notifications',
        name: 'Notifications',
        description:
            'We\'ll send you notifications about likes, comments, messages, and live streams you follow.',
        icon: Icons.notifications_outlined,
        permission: Permission.notification,
      ),
    ];

    // Filter out permissions not available on current platform
    return list.where(_isPermissionAvailable).toList();
  }

  /// Returns the appropriate photos/storage permission for the platform.
  /// iOS: Permission.photos. Android 13+: photos. Android 12-: storage.
  static Permission get _photosOrStoragePermission {
    if (Platform.isIOS) return Permission.photos;
    return Permission
        .photos; // Android 13+; for older Android see _requestPhotosOrStorage
  }

  static bool _isPermissionAvailable(OnboardingPermissionConfig config) {
    // Notification permission flow differs on iOS - may not be requestable in same way
    if (config.id == 'notifications' && Platform.isIOS) {
      // iOS: notification permission is typically requested via Firebase/APNs
      // or when we first need it. Still show it - permission_handler supports it.
      return true;
    }
    return true;
  }

  /// Check if all given permissions are already granted.
  static Future<bool> areAllGranted(
    List<OnboardingPermissionConfig> permissions,
  ) async {
    for (final p in permissions) {
      final status = await p.permission.status;
      if (!status.isGranted &&
          !status.isLimited &&
          !status.isProvisional &&
          !status.isRestricted) {
        return false;
      }
    }
    return true;
  }
}
