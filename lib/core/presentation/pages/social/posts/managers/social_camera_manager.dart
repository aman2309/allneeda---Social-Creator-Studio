import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../../services/permission_helper.dart';

/// Manager for camera operations (photos and videos)
class SocialCameraManager extends ChangeNotifier {
  SocialCameraManager();

  // Single CameraController for both photo and video modes
  CameraController? _cameraController;
  List<CameraDescription>? _availableCameras;
  bool _isCameraInitialized = false;
  bool _hasCameraPermission = false;
  bool _isFlashOn = false;

  // Getters
  CameraController? get cameraController => _cameraController;
  CameraController? get cameraControllerForVideo => _cameraController; // Alias for compatibility
  bool get isCameraInitialized => _isCameraInitialized;
  bool get hasCameraPermission => _hasCameraPermission;
  bool get isFlashOn => _isFlashOn;

  /// Check camera permission (no request - use PermissionHelper). Returns true if granted.
  Future<bool> checkCameraPermission(BuildContext context) async {
    final granted = await PermissionHelper.instance.checkForFeature(
      context,
      permission: Permission.camera,
      featureName: 'camera',
    );
    _hasCameraPermission = granted;
    notifyListeners();
    return granted;
  }

  /// Picks a camera matching [preferredLensDirection], then falls back to back,
  /// front, or the first available device.
  CameraDescription _cameraForPreferredLens(CameraLensDirection preferred) {
    final list = _availableCameras!;
    CameraDescription? firstLens(CameraLensDirection d) {
      for (final c in list) {
        if (c.lensDirection == d) return c;
      }
      return null;
    }

    return firstLens(preferred) ??
        firstLens(CameraLensDirection.back) ??
        firstLens(CameraLensDirection.front) ??
        list.first;
  }

  /// Initialize camera (for both photo and video modes)
  /// Set [force] to true to reinitialize even if already initialized
  ///
  /// [preferredLensDirection] defaults to back for existing callers (e.g. scanning).
  Future<bool> initializeCamera({
    bool force = false,
    CameraLensDirection preferredLensDirection = CameraLensDirection.back,
  }) async {
    if (_isCameraInitialized && !force) return true;

    // If force reinitializing, drop UI reference before native dispose.
    if (force && _cameraController != null) {
      final old = _cameraController;
      _cameraController = null;
      _isCameraInitialized = false;
      notifyListeners();
      try {
        await old?.dispose();
      } catch (e) {
        debugPrint('Error disposing camera during force reinit: $e');
      }
    }

    try {
      _availableCameras = await availableCameras();
      if (_availableCameras == null || _availableCameras!.isEmpty) {
        debugPrint('No cameras available');
        return false;
      }

      final camera = _cameraForPreferredLens(preferredLensDirection);

      _cameraController = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: true,
      );

      await _cameraController!.initialize();
      _isCameraInitialized = true;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Failed to initialize camera: $e');
      return false;
    }
  }

  /// Alias for compatibility with existing code
  Future<bool> initializeVideoCamera() => initializeCamera();

  /// Switch camera between front and back
  Future<void> switchCamera() async {
    if (_availableCameras == null || _availableCameras!.length < 2) return;
    if (_cameraController == null) return;

    final currentDirection = _cameraController!.description.lensDirection;
    final newDirection = currentDirection == CameraLensDirection.back
        ? CameraLensDirection.front
        : CameraLensDirection.back;

    final newCamera = _availableCameras!.firstWhere(
      (cam) => cam.lensDirection == newDirection,
      orElse: () => _availableCameras!.first,
    );

    final oldController = _cameraController;
    _cameraController = null;
    _isCameraInitialized = false;
    notifyListeners();

    if (oldController != null) {
      try {
        await oldController.dispose();
      } catch (e) {
        debugPrint('Error disposing camera during switch: $e');
      }
    }

    _cameraController = CameraController(
      newCamera,
      ResolutionPreset.high,
      enableAudio: true,
    );

    await _cameraController!.initialize();

    // Restore flash state
    if (_isFlashOn) {
      await _cameraController!.setFlashMode(FlashMode.torch);
    }

    notifyListeners();
  }

  /// Alias for compatibility
  Future<void> switchVideoCamera() => switchCamera();

  /// Toggle torch/flash
  Future<void> toggleTorch() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      _isFlashOn = !_isFlashOn;
      await _cameraController!.setFlashMode(
        _isFlashOn ? FlashMode.torch : FlashMode.off,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to toggle torch: $e');
    }
  }

  /// Dispose camera controller
  Future<void> disposeCamera() async {
    final controller = _cameraController;
    if (controller == null) return;

    _cameraController = null;
    _isCameraInitialized = false;
    _isFlashOn = false;
    notifyListeners();

    try {
      await controller.dispose();
    } catch (e) {
      debugPrint('Error disposing camera: $e');
    }
  }

  /// Alias for compatibility
  Future<void> disposeVideoCamera() => disposeCamera();

  /// Dispose all camera resources
  @override
  void dispose() {
    final controller = _cameraController;
    _cameraController = null;
    _isCameraInitialized = false;
    if (controller != null) {
      unawaited(
        controller.dispose().catchError(
          (Object e) => debugPrint('Error disposing camera in manager: $e'),
        ),
      );
    }
    super.dispose();
  }
}
