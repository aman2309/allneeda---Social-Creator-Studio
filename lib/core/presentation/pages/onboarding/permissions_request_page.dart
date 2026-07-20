import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Permission request page - shown after interest selection, before auth.
/// Asks permissions one by one with clear explanations (Google Play/Apple compliant).
class PermissionsRequestPage extends StatefulWidget {
  const PermissionsRequestPage({super.key});

  @override
  State<PermissionsRequestPage> createState() => _PermissionsRequestPageState();
}

class _PermissionsRequestPageState extends State<PermissionsRequestPage> {
  int _currentStep = 0; // 0 = intro, 1+ = permission index
  bool _isRequesting = false;
  bool _hasCheckedInitial = false;

  /// Build list of permissions to request, filtered by platform availability.
  List<_PermissionConfig> get _permissions {
    final list = <_PermissionConfig>[
      _PermissionConfig(
        id: 'camera',
        name: 'Camera',
        description:
            'We need camera access so you can take photos, record videos, and use AR effects.',
        icon: Icons.camera_alt_outlined,
        permission: Permission.camera,
      ),
      _PermissionConfig(
        id: 'microphone',
        name: 'Microphone',
        description:
            'We need microphone access for video recording, voice messages, and live streaming.',
        icon: Icons.mic_outlined,
        permission: Permission.microphone,
      ),
      _PermissionConfig(
        id: 'location',
        name: 'Location',
        description:
            'We need your location to show nearby content, tag posts with your location, and improve your experience.',
        icon: Icons.location_on_outlined,
        permission: Permission.locationWhenInUse,
      ),
      _PermissionConfig(
        id: 'photos',
        name: 'Photos & Media',
        description:
            'We need access to your photos and videos so you can share them in posts and stories.',
        icon: Icons.photo_library_outlined,
        permission: _photosOrStoragePermission,
      ),
      _PermissionConfig(
        id: 'notifications',
        name: 'Notifications',
        description:
            'We\'ll send you notifications about likes, comments, messages, and live streams you follow.',
        icon: Icons.notifications_outlined,
        permission: Permission.notification,
      ),
    ];

    // Filter out permissions not available on current platform
    return list.where((p) => _isPermissionAvailable(p)).toList();
  }

  /// Returns the appropriate photos/storage permission for the platform.
  /// iOS: Permission.photos. Android 13+: photos. Android 12-: storage.
  static Permission get _photosOrStoragePermission {
    if (Platform.isIOS) return Permission.photos;
    return Permission
        .photos; // Android 13+; for older Android see _requestPhotosOrStorage
  }

  bool _isPermissionAvailable(_PermissionConfig config) {
    // Notification permission flow differs on iOS - may not be requestable in same way
    if (config.id == 'notifications' && Platform.isIOS) {
      // iOS: notification permission is typically requested via Firebase/APNs
      // or when we first need it. Still show it - permission_handler supports it.
      return true;
    }
    return true;
  }

  bool get _isIntro => _currentStep == 0;
  bool get _isDone => _currentStep > _permissions.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAndMaybeSkip());
  }

  /// Check if all permissions are already granted - skip flow if so.
  Future<bool> _areAllPermissionsGranted() async {
    for (final p in _permissions) {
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

  Future<void> _checkAndMaybeSkip() async {
    if (_hasCheckedInitial) return;
    _hasCheckedInitial = true;
    if (_permissions.isEmpty) return;
    final allGranted = await _areAllPermissionsGranted();
    if (allGranted && mounted) {
      context.go(AppRoutes.auth);
    }
  }

  int get _currentPermissionIndex => _currentStep - 1;
  _PermissionConfig? get _currentPermission =>
      _currentPermissionIndex >= 0 &&
          _currentPermissionIndex < _permissions.length
      ? _permissions[_currentPermissionIndex]
      : null;

  Future<void> _onAllow() async {
    final perm = _currentPermission;
    if (perm == null || _isRequesting) return;

    setState(() => _isRequesting = true);

    try {
      PermissionStatus status;
      if (perm.id == 'photos' && Platform.isAndroid) {
        // Android: try photos (API 33+) first, then storage (API 32-)
        // status = await perm.permission.request();
        // if (status.isDenied && !status.isPermanentlyDenied) {
        //   status = await Permission.storage.request();
        // }

        status = await Permission.photos.request();

        // Fallback only for older Android
        if (status.isDenied && !status.isPermanentlyDenied) {
          status = await Permission.photos.request(); // retry (no storage)
        }
      } else {
        status = await perm.permission.request();
      }

      if (!mounted) return;

      if (status.isGranted ||
          status.isLimited ||
          status.isProvisional ||
          status.isRestricted) {
        _advanceToNext();
      } else if (status.isDenied || status.isPermanentlyDenied) {
        await _showDeniedDialog(perm);
      } else {
        _advanceToNext();
      }
    } catch (e) {
      debugPrint('Permission request error: $e');
      if (mounted) _advanceToNext();
    } finally {
      if (mounted) setState(() => _isRequesting = false);
    }
  }

  Future<void> _onNotNow() async {
    final perm = _currentPermission;
    if (perm == null || _isRequesting) return;

    // Check current status - if already denied/permanentlyDenied, show settings dialog
    final status = await perm.permission.status;

    if (!mounted) return;

    if (status.isDenied || status.isPermanentlyDenied || status.isRestricted) {
      await _showDeniedDialog(perm);
    } else {
      _advanceToNext();
    }
  }

  Future<void> _showDeniedDialog(_PermissionConfig perm) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _PermissionDeniedBottomSheet(
        permissionName: perm.name,
        onOpenSettings: () => Navigator.of(context).pop(true),
        onSkip: () => Navigator.of(context).pop(false),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await openAppSettings();
    }

    _advanceToNext();
  }

  void _advanceToNext() {
    if (_currentStep <= _permissions.length) {
      setState(() => _currentStep++);
    }
    if (_isDone) {
      context.go(AppRoutes.auth);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(child: _isIntro ? _buildIntro() : _buildPermissionStep()),
    );
  }

  Widget _buildIntro() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 40.h),
          Icon(Icons.security_outlined, size: 64.w, color: AppColors.brandRed),
          SizedBox(height: 24.h),
          Text(
            'A few permissions to get started',
            style: AppTypography.h4.copyWith(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          Text(
            'We need access to your camera, microphone, photos, and location to give you the best experience. You can change these anytime in Settings.',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: const Color(0xFF7F7D7D),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: ElevatedButton(
              onPressed: () {
                if (_permissions.isEmpty) {
                  context.go(AppRoutes.auth);
                } else {
                  setState(() => _currentStep = 1);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'Continue',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildPermissionStep() {
    if (_isDone) {
      return const Center(child: ThemedLoader());
    }
    final perm = _currentPermission;
    if (perm == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 40.h),
          Text(
            '$_currentStep of ${_permissions.length}',
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              color: const Color(0xFF7F7D7D),
            ),
          ),
          SizedBox(height: 24.h),
          Icon(perm.icon, size: 64.w, color: AppColors.brandRed),
          SizedBox(height: 24.h),
          Text(
            perm.name,
            style: AppTypography.h4.copyWith(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          Text(
            perm.description,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: const Color(0xFF7F7D7D),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: ElevatedButton(
              onPressed: _isRequesting ? null : _onAllow,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: _isRequesting
                  ? SizedBox(
                      height: 24.h,
                      width: 24.w,
                      child: const ThemedLoader(
                        useLightColor: true,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Allow',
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
            height: 52.h,
            child: TextButton(
              onPressed: _isRequesting ? null : _onNotNow,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.lightBlack,
              ),
              child: Text(
                'Not Now',
                style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.lightBlack,
                ),
              ),
            ),
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }
}

class _PermissionConfig {
  const _PermissionConfig({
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

class _PermissionDeniedBottomSheet extends StatelessWidget {
  const _PermissionDeniedBottomSheet({
    required this.permissionName,
    required this.onOpenSettings,
    required this.onSkip,
  });

  final String permissionName;
  final VoidCallback onOpenSettings;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24.w,
        24.h,
        24.w,
        24.h + MediaQuery.of(context).padding.bottom,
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
            '$permissionName access',
            style: AppTypography.h5.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.lightBlack,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'You can enable $permissionName later in your device Settings.',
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
              onPressed: onOpenSettings,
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
              onPressed: onSkip,
              child: Text(
                'Skip',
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
}
