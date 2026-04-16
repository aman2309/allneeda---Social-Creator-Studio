import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    await _showDeniedDialog(context, permission: permission, featureName: featureName);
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

  // /// Check storage permission (for downloads).
  // Future<bool> checkStorageForFeature(
  //   BuildContext context, {
  //   String? featureName,
  // }) async {
  //   return checkForFeature(
  //     context,
  //     permission: Permission.storage,
  //     featureName: featureName,
  //   );
  // }
  Future<bool> checkStorageForFeature(
      BuildContext context, {
        String? featureName,
      }) async {
    // Android 13+ fix
    final status = await Permission.photos.status;

    if (status.isGranted ||
        status.isLimited ||
        status.isProvisional ||
        status.isRestricted) {
      return true;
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
    return checkForFeature(
      context,
      permission: Permission.locationWhenInUse,
      featureName: featureName,
    );
  }

  Future<void> _showDeniedDialog(
    BuildContext context, {
    Permission? permission,
    String? permissionName,
    String? featureName,
  }) async {
    final name = permissionName ?? _permissionDisplayName(permission!);

    final openSettings = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _buildDeniedSheet(ctx, name, featureName),
    );

    if (openSettings == true) {
      await openAppSettings();
    }
  }

  Widget _buildDeniedSheet(
    BuildContext ctx,
    String name,
    String? featureName,
  ) {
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
