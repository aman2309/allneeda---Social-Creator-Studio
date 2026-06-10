import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../../themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Fullscreen camera/background layer for SocialCreatePage.
/// Uses CameraController for both photo and video modes.
class SocialCameraBackground extends StatelessWidget {
  const SocialCameraBackground({
    super.key,
    required this.isPhotoMode,
    required this.isVideoMode,
    required this.hasCameraPermission,
    required this.backgroundImagePath,
    this.cameraController,
    @Deprecated('Use cameraController instead') this.videoCameraController,
  });

  final bool isPhotoMode;
  final bool isVideoMode;
  final bool hasCameraPermission;
  final String backgroundImagePath;
  final CameraController? cameraController;
  @Deprecated('Use cameraController instead')
  final CameraController? videoCameraController;

  /// Get the active camera controller (prefer new parameter, fall back to deprecated)
  CameraController? get _activeController =>
      cameraController ?? videoCameraController;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      // Show the real camera feed when we're in Photo or Video mode and
      // camera permission is granted. Otherwise, fall back to the
      // provided background image (or a plain background color).
      child: _buildCameraPreview(),
    );
  }

  Widget _buildCameraPreview() {
    if (!hasCameraPermission) {
      return _buildFallbackBackground();
    }

    final controller = _activeController;
    final canPreview = controller != null &&
        (isPhotoMode || isVideoMode) &&
        _isControllerReadyForPreview(controller);

    if (canPreview) {
      return ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: controller.value.previewSize?.height ?? 1080,
            height: controller.value.previewSize?.width ?? 1920,
            child: CameraPreview(controller),
          ),
        ),
      );
    }

    // Camera not yet initialized - show loading
    if (isPhotoMode || isVideoMode) {
      return Container(
        color: AppColors.cameraBackground,
        child: const Center(
          child: const ThemedLoader(useLightColor: true),
        ),
      );
    }

    return _buildFallbackBackground();
  }

  bool _isControllerReadyForPreview(CameraController controller) {
    try {
      return controller.value.isInitialized;
    } catch (_) {
      return false;
    }
  }

  Widget _buildFallbackBackground() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.cameraBackground,
        image: backgroundImagePath.isNotEmpty
            ? DecorationImage(
                image: AssetImage(backgroundImagePath),
                fit: BoxFit.cover,
              )
            : null,
      ),
    );
  }
}
