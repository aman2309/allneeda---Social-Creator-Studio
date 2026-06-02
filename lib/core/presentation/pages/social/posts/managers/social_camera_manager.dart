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

  /// Initialize camera (for both photo and video modes)
  /// Set [force] to true to reinitialize even if already initialized
  Future<bool> initializeCamera({bool force = false}) async {
    if (_isCameraInitialized && !force) return true;

    // If force reinitializing, dispose existing controller first
    if (force && _cameraController != null) {
      try {
        await _cameraController!.dispose();
      } catch (e) {
        debugPrint('Error disposing camera during force reinit: $e');
      }
      _cameraController = null;
      _isCameraInitialized = false;
    }

    try {
      _availableCameras = await availableCameras();
      if (_availableCameras == null || _availableCameras!.isEmpty) {
        debugPrint('No cameras available');
        return false;
      }

      // Use back camera by default
      final camera = _availableCameras!.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => _availableCameras!.first,
      );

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

    await _cameraController!.dispose();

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
    if (_cameraController != null) {
      await _cameraController!.dispose();
      _cameraController = null;
      _isCameraInitialized = false;
      _isFlashOn = false;
      notifyListeners();
    }
  }

  /// Alias for compatibility
  Future<void> disposeVideoCamera() => disposeCamera();

  /// Dispose all camera resources
  @override
  void dispose() {
    _cameraController?.dispose();
    _cameraController = null;
    _isCameraInitialized = false;
    super.dispose();
  }
}
