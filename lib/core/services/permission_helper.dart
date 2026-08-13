import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';

import '../themes/app_colors.dart';
import '../themes/app_typography.dart';

/// Centralized permission helper. Permissions are requested only in the onboarding
/// flow. When user tries to use a feature that needs permission:
/// - If granted: proceed
/// - If denied: show "Open Settings" dialog, do NOT call .request()
class PermissionHelper {
  PermissionHelper._();

  static final PermissionHelper instance = PermissionHelper._();

  bool _isAccessGranted(PermissionStatus status) {
    return status.isGranted ||
        status.isLimited ||
        status.isProvisional ||
        status.isRestricted;
  }

  /// True when photos/storage (or gallery read probe on Android) is available.
  Future<bool> _hasStorageAccess() async {
    final photosStatus = await Permission.photos.status;
    if (_isAccessGranted(photosStatus)) return true;

    if (Platform.isAndroid) {
      final storageStatus = await Permission.storage.status;
      if (_isAccessGranted(storageStatus)) return true;

      try {
        final videosStatus = await Permission.videos.status;
        if (_isAccessGranted(videosStatus)) return true;
      } catch (_) {
        // videos permission not available on this platform build
      }

      // permission_handler can falsely report denied on Android when access exists
      try {
        final paths = await PhotoManager.getAssetPathList(
          type: RequestType.common,
          hasAll: false,
          filterOption: FilterOptionGroup(),
        );
        if (paths.isNotEmpty) return true;
      } catch (_) {}
    }

    return false;
  }

  /// Check if permission is granted. Does not request.
  Future<bool> isGranted(Permission permission) async {
    final status = await permission.status;
    return status.isGranted ||
        status.isLimited ||
        status.isProvisional ||
        status.isRestricted;
  }

  /// Check permission for a feature. If denied, shows bottom sheet with
  /// "Open Settings" and "Cancel". Returns true only if granted.
  /// Call this before using camera, mic, etc. - never calls .request().
  Future<bool> checkForFeature(
    BuildContext context, {
    required Permission permission,
    String? featureName,
  }) async {
    final status = await permission.status;

    if (status.isGranted ||
        status.isLimited ||
        status.isProvisional ||
        status.isRestricted) {
      return true;
    }

    if (!context.mounted) return false;
    await _showDeniedDialog(
      context,
      permission: permission,
      featureName: featureName,
    );
    return false;
  }

  /// Check camera + microphone together (e.g. for live streaming).
  Future<bool> checkCameraAndMicForFeature(
    BuildContext context, {
    String? featureName,
  }) async {
    final camGranted = await isGranted(Permission.camera);
    final micGranted = await isGranted(Permission.microphone);

    if (camGranted && micGranted) return true;

    final permissionName = !camGranted && !micGranted
        ? 'Camera and Microphone'
        : (!camGranted ? 'Camera' : 'Microphone');

    if (!context.mounted) return false;
    await _showDeniedDialog(
      context,
      permissionName: permissionName,
      featureName: featureName,
    );
    return false;
  }

  /// Check photos permission (for PhotoManager). permission_handler has known
  /// bugs on Android (Permission.photos returns denied when granted). We check
  /// both permission_handler AND try a read - if either indicates access, allow.
  Future<bool> checkPhotosForFeature(
    BuildContext context, {
    String? featureName,
  }) async {
    // 1. Check permission_handler (works on iOS, sometimes wrong on Android)
    final perm = Platform.isIOS ? Permission.photos : Permission.photos;
    final status = await perm.status;
    if (status.isGranted ||
        status.isLimited ||
        status.isProvisional ||
        status.isRestricted) {
      return true;
    }

    // 2. On Android, also check storage (older APIs) - permission_handler bug workaround
    if (Platform.isAndroid) {
      final storageStatus = await Permission.storage.status;
      if (storageStatus.isGranted ||
          storageStatus.isLimited ||
          storageStatus.isRestricted) {
        return true;
      }
    }

    // 3. Try actual read - permission_handler can falsely report denied on Android
    try {
      final paths = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        hasAll: false,
        filterOption: FilterOptionGroup(),
      );
      if (paths.isNotEmpty) return true;
    } catch (_) {
      // No access
    }

    if (!context.mounted) return false;
    await _showDeniedDialog(
      context,
      permissionName: 'Photos & Media',
      featureName: featureName,
    );
    return false;
  }

  /// Check storage/photos for downloads without requesting.
  Future<bool> checkStorageForFeature(
    BuildContext context, {
    String? featureName,
  }) async {
    if (await _hasStorageAccess()) return true;

    if (!context.mounted) return false;

    await _showDeniedDialog(
      context,
      permissionName: 'Photos & Media',
      featureName: featureName,
    );

    return false;
  }

  /// Request storage/photos for downloads. Shows the system permission dialog first;
  /// only offers Open Settings when access is still missing (never auto-opens).
  Future<bool> requestStorageForDownload(
    BuildContext context, {
    String? featureName,
  }) async {
    if (await _hasStorageAccess()) return true;
    if (!context.mounted) return false;

    var status = await Permission.photos.request();
    if (_isAccessGranted(status) || await _hasStorageAccess()) return true;

    if (Platform.isAndroid) {
      status = await Permission.storage.request();
      if (_isAccessGranted(status) || await _hasStorageAccess()) return true;

      try {
        status = await Permission.videos.request();
        if (_isAccessGranted(status) || await _hasStorageAccess()) return true;
      } catch (_) {}
    }

    if (!context.mounted) return false;

    await _showDeniedDialog(
      context,
      permissionName: 'Photos & Media',
      featureName: featureName,
    );
    return false;
  }

  /// Check location permission.
  Future<bool> checkLocationForFeature(
    BuildContext context, {
    String? featureName,
  }) async {
    if (await isLocationPermissionAllowed()) return true;

    if (!context.mounted) return false;
    await _showDeniedDialog(
      context,
      permission: Permission.locationWhenInUse,
      featureName: featureName,
    );
    return false;
  }

  /// True only when the app already has location permission.
  ///
  /// This never requests permission. Use it before any non-GPS location
  /// fallback (for example IP-based country defaults) so denied location
  /// consent disables location behavior across the app.
  Future<bool> isLocationPermissionAllowed() async {
    final status = await Permission.locationWhenInUse.status;
    return status.isGranted || status.isLimited || status.isProvisional;
  }

  /// True only when permission is granted and device GPS can be used.
  ///
  /// This never requests permission. Call it before enabling maps' current
  /// location layer or reading GPS coordinates.
  Future<bool> isDeviceLocationAllowed() async {
    if (!await isLocationPermissionAllowed()) return false;

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  /// Returns the current position only when location is already allowed.
  /// Never requests permission and returns null when access is unavailable.
  Future<Position?> getCurrentPositionIfAllowed({
    LocationAccuracy desiredAccuracy = LocationAccuracy.high,
  }) async {
    if (!await isDeviceLocationAllowed()) return null;
    return Geolocator.getCurrentPosition(desiredAccuracy: desiredAccuracy);
  }
  //
  // Future<void> _showDeniedDialog(
  //   BuildContext context, {
  //   Permission? permission,
  //   String? permissionName,
  //   String? featureName,
  // }) async {
  //   final name = permissionName ?? _permissionDisplayName(permission!);
  //
  //   final openSettings = await showModalBottomSheet<bool>(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     builder: (ctx) => _buildDeniedSheet(ctx, name, featureName),
  //   );
  //
  //   if (openSettings == true) {
  //     await openAppSettings();
  //   }
  // }
  Widget buildDeniedSheet(BuildContext ctx, String name, String? featureName) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24.w,
        24.h,
        24.w,
        24.h + MediaQuery.of(ctx).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$name access',
            style: AppTypography.h5.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            featureName != null
                ? '$name is required for $featureName. Enable it in your device Settings.'
                : 'You can enable $name in your device Settings.',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: const Color(0xFF7F7D7D),
              height: 1.5,
            ),
          ),
          SizedBox(height: 24.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'Open Settings',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.lightBlack,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeniedDialog(
      BuildContext context, {
        Permission? permission,
        String? permissionName,
        String? featureName,
      }) async {
    final name = permissionName ?? _permissionDisplayName(permission!);

    final openSettings = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: .75),
      builder: (ctx) => _buildDeniedDialog(
        ctx,
        name,
        featureName,
      ),
    );

    if (openSettings == true) {
      await openAppSettings();
    }
  }

  Widget _buildDeniedDialog(
      BuildContext ctx,
      String name,
      String? featureName,
      ) {
    return Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: 24.w,
          vertical: 28.h,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF0E0E0E),
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            /// Permission Icon
            Icon(
              _permissionIcon(name),
              color: Colors.white,
              size: 50.sp,
            ),

            SizedBox(height: 22.h),

            Text(
              "$name Permission",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 22.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),

            SizedBox(height: 12.h),

            Text(
              featureName != null
                  ? "Allow access to $name to continue $featureName."
                  : "Allow access to your $name from device settings.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                height: 1.6,
                color: const Color(0xFFBDBDBD),
              ),
            ),

            SizedBox(height: 30.h),

            SizedBox(
              width: double.infinity,
              height: 58.h,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFF171717),
                  foregroundColor: Colors.white,
                  side: BorderSide(
                    color: const Color(0xFF3A3A3A),
                    width: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  elevation: 0,
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  "Open Settings",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            SizedBox(height: 10.h),

            SizedBox(
              width: double.infinity,
              height: 58.h,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx, false),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFF171717),
                  foregroundColor: Colors.white,
                  side: BorderSide(
                    color: const Color(0xFF3A3A3A),
                    width: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                  elevation: 0,
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  "Cancel",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  IconData _permissionIcon(String permission) {
    switch (permission.toLowerCase()) {
      case 'camera':
        return Icons.camera_alt_outlined;

      case 'microphone':
        return Icons.mic_none_rounded;

      case 'location':
        return Icons.location_on_outlined;

      case 'photos & media':
        return Icons.photo_library_outlined;

      case 'storage':
        return Icons.folder_outlined;

      case 'notifications':
        return Icons.notifications_none_rounded;

      case 'camera and microphone':
        return Icons.videocam_outlined;

      default:
        return Icons.security_outlined;
    }
  }
  String _permissionDisplayName(Permission permission) {
    if (permission == Permission.camera) return 'Camera';
    if (permission == Permission.microphone) return 'Microphone';
    if (permission == Permission.photos) return 'Photos & Media';
    if (permission == Permission.storage) return 'Storage';
    if (permission == Permission.locationWhenInUse) return 'Location';
    if (permission == Permission.notification) return 'Notifications';
    return 'This permission';
  }
}
