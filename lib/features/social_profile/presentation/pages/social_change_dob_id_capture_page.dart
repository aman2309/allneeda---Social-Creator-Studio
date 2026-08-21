import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/features/social_profile/presentation/providers/change_dob_id_flow_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Step 2/3: Capture ID card (front or back) - Figma 1835-55517, 1835-55595.
enum IdCaptureMode { front, back }

class SocialChangeDobIdCapturePage extends StatefulWidget {
  const SocialChangeDobIdCapturePage({super.key, required this.mode});

  final IdCaptureMode mode;

  @override
  State<SocialChangeDobIdCapturePage> createState() =>
      _SocialChangeDobIdCapturePageState();
}

class _SocialChangeDobIdCapturePageState
    extends State<SocialChangeDobIdCapturePage> {
  CameraController? _controller;
  bool _isCapturing = false;
  String? _errorMessage;

  bool get _isFront => widget.mode == IdCaptureMode.front;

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
      if (mounted) {
        setState(() => _errorMessage = 'Camera permission is required');
      }
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty && mounted) {
        setState(() => _errorMessage = 'No camera available');
        return;
      }

      // Use rear camera for ID capture
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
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
        setState(() => _errorMessage = 'Failed to initialize camera: $e');
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    if (_isCapturing ||
        _controller == null ||
        !_controller!.value.isInitialized) {
      return;
    }

    setState(() => _isCapturing = true);

    try {
      final photo = await _controller!.takePicture();
      if (photo.path.isNotEmpty && mounted) {
        final provider = Provider.of<ChangeDobIdFlowProvider>(
          context,
          listen: false,
        );
        if (_isFront) {
          provider.setIdFrontPath(photo.path);
          if (mounted) {
            context.push(
              AppRoutes.socialChangeDobIdFrontPreview,
              extra: photo.path,
            );
          }
        } else {
          provider.setIdBackPath(photo.path);
          if (mounted) {
            context.push(
              AppRoutes.socialChangeDobIdBackPreview,
              extra: photo.path,
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to capture: $e'),
            backgroundColor: Colors.red,
          ),
        );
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
          _buildCameraPreview(),
          // Header
          Positioned(
            top: MediaQuery.of(context).padding.top + 8.h,
            left: 0,
            right: 0,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18.w,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    'Click a photo of your ID card',
                    style: AppTypography.h5.copyWith(
                      fontSize: 18.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Step and instructions
          Positioned(
            top: MediaQuery.of(context).padding.top + 60.h,
            left: 20.w,
            right: 20.w,
            child: Column(
              children: [
                Text(
                  'Step 2/3',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4.h),
                Text(
                  _isFront
                      ? 'Ensure your ID card is placed inside the box\nand avoid using flash to click picture'
                      : 'Ensure the back of your ID card is placed inside the box',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          // ID frame with label
          Positioned(
            left: 20.w,
            right: 20.w,
            top: 180.h,
            child: Column(
              children: [
                Container(
                  height: 226.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF353536),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: _buildCameraContent(),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  _isFront ? 'Front' : 'Back',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          // Capture button
          Positioned(
            left: 0,
            right: 0,
            bottom: 40.h,
            child: Center(
              child: GestureDetector(
                onTap: _isCapturing ? null : _capturePhoto,
                child: Container(
                  width: 80.w,
                  height: 80.w,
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

  Widget _buildCameraContent() {
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 48.w,
              color: Colors.white.withValues(alpha: 0.5),
            ),
            SizedBox(height: 8.h),
            Text(
              _errorMessage!,
              style: TextStyle(color: Colors.white70, fontSize: 12.sp),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ThemedLoader(useLightColor: true),
            SizedBox(height: 12.h),
            Text(
              'Starting camera...',
              style: TextStyle(color: Colors.white70, fontSize: 12.sp),
            ),
          ],
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: _controller!.value.previewSize?.height ?? 1080,
        height: _controller!.value.previewSize?.width ?? 1920,
        child: CameraPreview(_controller!),
      ),
    );
  }

  Widget _buildCameraPreview() {
    return Container(color: Colors.black);
  }
}
