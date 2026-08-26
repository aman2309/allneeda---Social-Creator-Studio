import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Camera capture screen for DOB change identity verification (selfie).
/// Captures photo and navigates to success. No upload or profile update.
class SocialChangeDobCameraPage extends StatefulWidget {
  const SocialChangeDobCameraPage({super.key});

  @override
  State<SocialChangeDobCameraPage> createState() =>
      _SocialChangeDobCameraPageState();
}

class _SocialChangeDobCameraPageState extends State<SocialChangeDobCameraPage> {
  CameraController? _controller;
  bool _isCapturing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    if (!mounted) return;
    final hasCam = await PermissionHelper.instance.checkForFeature(
      context,
      permission: Permission.camera,
      featureName: 'camera',
    );
    if (!hasCam) {
      if (mounted)
        setState(() => _errorMessage = 'Camera permission is required');
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty && mounted) {
        setState(() {
          _errorMessage = 'No camera available';
        });
        return;
      }

      // Use front camera for selfie
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await controller.initialize();

      if (mounted) {
        setState(() {
          _controller = controller;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to initialize camera: $e';
        });
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Widget _buildCameraPreview() {
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.camera_alt_outlined,
                size: 80.w,
                color: Colors.white.withValues(alpha: 0.5),
              ),
              SizedBox(height: 16.h),
              Text(
                _errorMessage!,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 14.sp,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ThemedLoader(useLightColor: true),
              SizedBox(height: 16.h),
              Text(
                'Starting camera...',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Same layout as social_create_page - FittedBox with swapped preview dimensions
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _controller!.value.previewSize?.height ?? 1080,
          height: _controller!.value.previewSize?.width ?? 1920,
          child: CameraPreview(_controller!),
        ),
      ),
    );
  }

  Future<void> _capturePhoto() async {
    if (_isCapturing ||
        _controller == null ||
        !_controller!.value.isInitialized) {
      return;
    }
    setState(() => _isCapturing = true);

    try {
      final XFile photo = await _controller!.takePicture();

      if (photo.path.isEmpty || !mounted) return;

      final profileProvider = Provider.of<ProfileProvider>(
        context,
        listen: false,
      );
      final pendingDob = profileProvider.pendingDobForVerification;

      if (pendingDob == null) {
        if (mounted) {
          AppSnackbar.showError('Please select your date of birth first.');
        }
        return;
      }

      // Just capture and navigate to success - no upload or profile update
      profileProvider.setPendingDobForVerification(null);

      if (mounted) {
        context.push(AppRoutes.socialChangeDobSuccess);
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError('Failed to capture: $e');
      }
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Live camera preview - full screen
          Positioned.fill(child: _buildCameraPreview()),
          // Close button - top left
          Positioned(
            top: MediaQuery.of(context).padding.top + 16.h,
            left: MediaQuery.of(context).padding.left + 16.w,
            child: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                width: 41.w,
                height: 41.w,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, size: 24.w, color: Colors.white),
              ),
            ),
          ),
          // Capture button at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 40.h,
            child: Center(
              child: GestureDetector(
                onTap: _isCapturing ? null : _capturePhoto,
                child: Container(
                  width: 82.w,
                  height: 82.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4.w),
                    gradient: _isCapturing
                        ? null
                        : const LinearGradient(
                            colors: [
                              AppColors.dashboardPink,
                              AppColors.dashboardOrange,
                            ],
                          ),
                    color: _isCapturing
                        ? Colors.white.withValues(alpha: 0.3)
                        : null,
                  ),
                  child: _isCapturing
                      ? SizedBox(
                          width: 24.w,
                          height: 24.w,
                          child: const ThemedLoader(
                            useLightColor: true,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(Icons.camera_alt, size: 36.w, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
