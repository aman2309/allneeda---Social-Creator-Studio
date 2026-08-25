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
  bool _isDisposing = false;
  bool _isInitializing = false;

  // Getters
  CameraController? get cameraController => _cameraController;
  CameraController? get cameraControllerForVideo =>
      _cameraController; // Alias for compatibility
  bool get isCameraInitialized => _isCameraInitialized;
  bool get hasCameraPermission => _hasCameraPermission;
  bool get isFlashOn => _isFlashOn;
  bool get isDisposing => _isDisposing;
  bool get isInitializing => _isInitializing;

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

  // Static cache and lock for available cameras to prevent repeated native calls
  // and concurrent access that trigger CameraX assertion errors.
  static List<CameraDescription>? _cachedCameras;
  static bool _isFetchingCameras = false;

  /// Initialize camera (for both photo and video modes)
  /// Set [force] to true to reinitialize even if already initialized
  ///
  /// [preferredLensDirection] defaults to back for existing callers (e.g. scanning).
  Future<bool> initializeCamera({
    bool force = false,
    CameraLensDirection preferredLensDirection = CameraLensDirection.back,
  }) async {
    // If already initializing or disposing, skip to avoid multiple
    // simultaneous native calls that can trigger CameraX assertion errors.
    if (_isInitializing && !force) return true;

    // If a disposal is already happening, wait for it to finish.
    while (_isDisposing) {
      debugPrint('SocialCameraManager: Waiting for disposal to finish...');
      await Future.delayed(const Duration(milliseconds: 100));
    }

    if (_isCameraInitialized && !force) return true;

    _isInitializing = true;
    notifyListeners();

    // If force reinitializing, dispose properly first.
    if (force && _cameraController != null) {
      await disposeCamera();
    }

    try {
      if (_cachedCameras == null || force) {
        // Double-check lock for fetching cameras
        while (_isFetchingCameras) {
          await Future.delayed(const Duration(milliseconds: 50));
        }

        if (_cachedCameras == null || force) {
          _isFetchingCameras = true;
          try {
            _cachedCameras = await availableCameras();
          } finally {
            _isFetchingCameras = false;
          }
        }
      }
      _availableCameras = _cachedCameras;

      if (_availableCameras == null || _availableCameras!.isEmpty) {
        debugPrint('No cameras available');
        _isInitializing = false;
        notifyListeners();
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
      _isInitializing = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Failed to initialize camera: $e');
      _isInitializing = false;
      _isCameraInitialized = false;
      notifyListeners();
      return false;
    } finally {
      _isInitializing = false;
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
        debugPrint('SocialCameraManager: Disposing old camera for switch...');
        await oldController.dispose();
      } catch (e) {
        debugPrint(
          'SocialCameraManager: Error disposing camera during switch: $e',
        );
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
    // If initialization is in progress, wait up to 3 seconds for it to finish
    // to avoid CameraX "Observer.onChanged was null" assertion error.
    var waitMs = 0;
    const maxWaitMs = 3000;
    while (_isInitializing && waitMs < maxWaitMs) {
      await Future.delayed(const Duration(milliseconds: 100));
      waitMs += 100;
    }
    if (_isInitializing) {
      debugPrint(
        'SocialCameraManager: Init still running after ${maxWaitMs}ms, forcing disposal.',
      );
      _isInitializing = false;
    }

    final controller = _cameraController;
    if (controller == null || _isDisposing) return;

    debugPrint('SocialCameraManager: Disposing camera controller...');
    _isDisposing = true;

    // 1. Mark as uninitialized immediately to prevent UI from accessing it
    _isCameraInitialized = false;
    _isFlashOn = false;
    notifyListeners();

    try {
      // 2. Perform native disposal and wait for it
      await controller.dispose();
      debugPrint('SocialCameraManager: Native camera disposal complete.');
    } catch (e) {
      debugPrint('SocialCameraManager: Error during native disposal: $e');
    } finally {
      // 3. Finally clear the reference and flag
      _cameraController = null;
      _isDisposing = false;
    }
  }

  /// Alias for compatibility
  Future<void> disposeVideoCamera() => disposeCamera();

  /// Dispose all camera resources
  @override
  void dispose() {
    _isCameraInitialized = false;
    final controller = _cameraController;
    _cameraController = null;
    if (controller != null) {
      // For object disposal, we still fire and forget but log it
      controller.dispose().catchError((e) {
        debugPrint('SocialCameraManager: Error in final dispose: $e');
      });
    }
    super.dispose();
  }
}
