import 'dart:async';
import 'dart:io';

import 'package:deepar_flutter_plus/deepar_flutter_plus.dart';
import 'package:deepar_flutter_plus/src/utils.dart' show CameraDirection;
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/constants/deepar_effects.dart';
import 'package:mr_amani_customer_app/core/constants/deepar_license_config.dart';
import 'package:mr_amani_customer_app/core/utils/deepar_media_processor.dart';
import 'package:permission_handler/permission_handler.dart';

/// Service for managing DeepAR SDK lifecycle and operations
/// Implements singleton pattern for global access
class DeepARService {
  DeepARService._();

  static DeepARService? _instance;

  /// Get singleton instance of DeepARService
  static DeepARService get instance {
    _instance ??= DeepARService._();
    return _instance!;
  }

  DeepArControllerPlus? _controller;
  bool _isInitialized = false;
  bool _isPreviewReady = false;
  bool _disposeInProgress = false;
  Completer<void>? _previewReadyCompleter;
  Future<void> _operationChain = Future.value();
  String? _currentEffect;
  bool _isRecording = false;

  // Stream controllers for state management
  StreamController<bool> _initializationController =
      StreamController<bool>.broadcast();
  StreamController<String> _effectChangeController =
      StreamController<String>.broadcast();
  StreamController<String> _errorController =
      StreamController<String>.broadcast();

  /// Get the DeepAR controller instance
  DeepArControllerPlus? get controller => _controller;

  /// Check if DeepAR is initialized
  bool get isInitialized => _isInitialized;

  /// True while [dispose] is running — callers should wait before re-init.
  bool get isDisposing => _disposeInProgress;

  /// True after [DeepArPreviewPlus] has reported view created and SDK is ready.
  bool get isPreviewReady => _isPreviewReady;

  /// Get currently loaded effect ID
  String? get currentEffect => _currentEffect;

  /// Whether the DeepAR preview is using the front camera.
  bool get isFrontCamera =>
      _controller?.cameraDirection == CameraDirection.front;

  /// Stream for initialization status updates
  Stream<bool> get initializationStream => _initializationController.stream;

  /// Stream for effect change updates
  Stream<String> get effectChangeStream => _effectChangeController.stream;

  /// Stream for error updates
  Stream<String> get errorStream => _errorController.stream;

  Future<T> _runSerialized<T>(Future<T> Function() action) {
    final run = _operationChain.then((_) => action());
    _operationChain = run.then((_) {}, onError: (_) {});
    return run;
  }

  /// Called by [DeepARCameraWidget] when the native preview surface is ready.
  void markPreviewReady() {
    if (_disposeInProgress) return;
    _isPreviewReady = true;
    final completer = _previewReadyCompleter;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  void _markPreviewNotReady() {
    _isPreviewReady = false;
    _previewReadyCompleter = null;
  }

  /// Waits until preview is mounted and the controller reports initialized.
  Future<bool> waitForPreviewReady({
    Duration timeout = const Duration(seconds: 12),
  }) async {
    if (_disposeInProgress) return false;

    if (_isPreviewReady && (_controller?.isInitialized ?? false)) {
      return true;
    }

    _previewReadyCompleter ??= Completer<void>();
    try {
      await _previewReadyCompleter!.future.timeout(timeout);
    } on TimeoutException {
      debugPrint('DeepAR: Timed out waiting for preview');
      return false;
    }

    final deadline = DateTime.now().add(timeout);
    while (!(_controller?.isInitialized ?? false)) {
      if (_disposeInProgress || DateTime.now().isAfter(deadline)) {
        debugPrint('DeepAR: Controller not initialized after preview ready');
        return false;
      }
      await Future.delayed(const Duration(milliseconds: 80));
    }
    return true;
  }

  /// Initialize DeepAR with platform-specific API keys
  Future<bool> initialize() {
    return _runSerialized(() async {
      if (_disposeInProgress) {
        debugPrint('DeepAR: initialize skipped — dispose in progress');
        return false;
      }

      if (_isInitialized && _controller != null) {
        debugPrint('DeepAR already initialized');
        return true;
      }

      try {
        debugPrint('Initializing DeepAR...');
        _markPreviewNotReady();

        final cameraStatus = await Permission.camera.status;
        if (!cameraStatus.isGranted &&
            !cameraStatus.isLimited &&
            !cameraStatus.isProvisional) {
          const errorMsg = 'Camera permission denied';
          debugPrint('DeepAR: $errorMsg');
          _errorController.add(errorMsg);
          return false;
        }

        _controller = DeepArControllerPlus();

        final result = await _controller!.initialize(
          androidLicenseKey: DeepARLicenseConfig.androidLicenseKey,
          iosLicenseKey: DeepARLicenseConfig.iosLicenseKey,
          resolution: Resolution.medium,
        );

        if (!result.success) {
          final errorMsg = 'DeepAR initialization failed: ${result.message}';
          debugPrint('DeepAR: $errorMsg');
          _errorController.add(errorMsg);
          _controller = null;
          return false;
        }

        _isInitialized = true;
        if (!_initializationController.isClosed) {
          _initializationController.add(true);
        }
        debugPrint('DeepAR initialized successfully');
        return true;
      } catch (e) {
        final errorMsg = 'DeepAR initialization error: $e';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
        _controller = null;
        _isInitialized = false;
        return false;
      }
    });
  }

  /// Load an AR effect by effect ID
  Future<void> loadEffect(String effectId) {
    return _runSerialized(() async {
      if (_disposeInProgress) return;

      if (!_isInitialized || _controller == null) {
        const errorMsg = 'DeepAR not initialized';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
        return;
      }

      if (_currentEffect == effectId) {
        debugPrint('DeepAR: Effect $effectId already active');
        return;
      }

      try {
        final effectPath = DeepAREffects.getEffectPath(effectId);

        if (effectPath == null) {
          final errorMsg = 'Unknown effect: $effectId';
          debugPrint('DeepAR: $errorMsg');
          _errorController.add(errorMsg);
          return;
        }

        if (effectPath.isEmpty) {
          debugPrint('DeepAR: Clearing effect');
          _currentEffect = null;
          if (!_effectChangeController.isClosed) {
            _effectChangeController.add('none');
          }
          return;
        }

        debugPrint('DeepAR: Loading effect $effectId from $effectPath');
        await _controller!.switchEffect(effectPath);
        _currentEffect = effectId;
        if (!_effectChangeController.isClosed) {
          _effectChangeController.add(effectId);
        }
        debugPrint('DeepAR: Effect loaded successfully');
      } catch (e) {
        final errorMsg = 'Failed to load effect $effectId: $e';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
      }
    });
  }

  Future<void> switchEffect(String effectId) => loadEffect(effectId);

  Future<void> clearEffect() => loadEffect('none');

  Future<File?> takeSnapshot() {
    return _runSerialized(() async {
      if (!_isInitialized || _controller == null) {
        const errorMsg = 'DeepAR not initialized';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
        return null;
      }

      final ready = await waitForPreviewReady();
      if (!ready) {
        const errorMsg = 'AR camera is not ready yet';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
        return null;
      }

      try {
        debugPrint('DeepAR: Taking snapshot...');
        await Future.delayed(const Duration(milliseconds: 150));
        final file = await _controller!.takeScreenshot();
        if (!await file.exists()) {
          debugPrint('DeepAR: Snapshot file missing at ${file.path}');
          return null;
        }
        final normalized =
            await DeepARMediaProcessor.normalizeSnapshotForUpload(file);
        debugPrint('DeepAR: Snapshot ready at ${normalized.path}');
        return normalized;
      } catch (e) {
        final errorMsg = 'Error taking snapshot: $e';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
        return null;
      }
    });
  }

  bool get isRecording => _isRecording;

  Future<bool> startRecording() {
    return _runSerialized(() async {
      if (!_isInitialized || _controller == null) {
        const errorMsg = 'DeepAR not initialized';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
        return false;
      }

      final ready = await waitForPreviewReady();
      if (!ready) {
        const errorMsg = 'AR camera is not ready yet';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
        return false;
      }

      if (_isRecording) {
        try {
          await _controller!.stopVideoRecording();
          _isRecording = false;
          await Future.delayed(const Duration(milliseconds: 300));
        } catch (e) {
          _isRecording = false;
          await Future.delayed(const Duration(milliseconds: 300));
        }
      }

      try {
        debugPrint('DeepAR: Starting video recording');
        await _controller!.startVideoRecording();
        _isRecording = true;
        return true;
      } catch (e) {
        final errorStr = e.toString().toLowerCase();
        if (errorStr.contains('already in progress') ||
            errorStr.contains('recording in progress')) {
          _isRecording = true;
          return true;
        }
        final errorMsg = 'Error starting recording: $e';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
        _isRecording = false;
        return false;
      }
    });
  }

  Future<String?> stopRecording() {
    return _runSerialized(() async {
      if (!_isInitialized || _controller == null) {
        const errorMsg = 'DeepAR not initialized';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
        return null;
      }

      try {
        final file = await _controller!.stopVideoRecording();
        _isRecording = false;
        if (!await file.exists()) {
          debugPrint('DeepAR: Recorded video file missing at ${file.path}');
          return null;
        }
        debugPrint('DeepAR: Video recording stopped, file path: ${file.path}');
        return file.path;
      } catch (e) {
        final errorStr = e.toString().toLowerCase();
        if (errorStr.contains('no recording') ||
            errorStr.contains('not recording')) {
          _isRecording = false;
          return null;
        }
        final errorMsg = 'Error stopping recording: $e';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
        _isRecording = false;
        return null;
      }
    });
  }

  Future<void> switchCamera() {
    return _runSerialized(() async {
      if (!_isInitialized || _controller == null) return;
      try {
        await _controller!.flipCamera();
        debugPrint('DeepAR: Camera flipped to ${_controller!.cameraDirection}');
      } catch (e) {
        debugPrint('DeepAR: Error switching camera: $e');
        _errorController.add('Error switching camera: $e');
      }
    });
  }

  Future<void> dispose() {
    return _runSerialized(() async {
      if (!_isInitialized && _controller == null) {
        _markPreviewNotReady();
        return;
      }

      _disposeInProgress = true;
      try {
        debugPrint('DeepAR: Disposing resources');
        _markPreviewNotReady();

        if (_isRecording && _controller != null) {
          try {
            await _controller!.stopVideoRecording();
          } catch (e) {
            debugPrint('DeepAR: Error stopping recording during dispose: $e');
          }
          _isRecording = false;
        }

        if (_controller != null) {
          await _controller!.destroy();
          _controller = null;
        }

        _isInitialized = false;
        _currentEffect = null;

        // Let native camera/GL fully release before the next initialize().
        await Future.delayed(const Duration(milliseconds: 500));

        debugPrint('DeepAR: Resources disposed');
      } catch (e) {
        debugPrint('Error disposing DeepAR: $e');
      } finally {
        _disposeInProgress = false;
      }
    });
  }

  Future<void> reset() async {
    await dispose();
    _instance = null;
  }
}
