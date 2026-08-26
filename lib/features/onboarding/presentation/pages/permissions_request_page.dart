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
import 'package:mr_amani_customer_app/features/onboarding/presentation/utils/onboarding_permissions_catalog.dart';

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

  /// Permissions to request, filtered by platform availability.
  List<OnboardingPermissionConfig> get _permissions =>
      OnboardingPermissionsCatalog.permissions;

  bool get _isIntro => _currentStep == 0;
  bool get _isDone => _currentStep > _permissions.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAndMaybeSkip());
  }

  Future<void> _checkAndMaybeSkip() async {
    if (_hasCheckedInitial) return;
    _hasCheckedInitial = true;
    if (_permissions.isEmpty) return;
    final allGranted = await OnboardingPermissionsCatalog.areAllGranted(
      _permissions,
    );
    if (allGranted && mounted) {
      context.go(AppRoutes.auth);
    }
  }

  int get _currentPermissionIndex => _currentStep - 1;
  OnboardingPermissionConfig? get _currentPermission =>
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

  Future<void> _showDeniedDialog(OnboardingPermissionConfig perm) async {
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
