import 'dart:async';
import 'dart:io';

import 'package:deepar_flutter_plus/deepar_flutter_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/constants/deepar_effects.dart';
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
  String? _currentEffect;
  bool _isRecording = false;

  // Stream controllers for state management
  StreamController<bool> _initializationController =
      StreamController<bool>.broadcast();
  StreamController<String> _effectChangeController =
      StreamController<String>.broadcast();
  StreamController<String> _errorController = StreamController<String>.broadcast();

  /// Get the DeepAR controller instance
  DeepArControllerPlus? get controller => _controller;

  /// Check if DeepAR is initialized
  bool get isInitialized => _isInitialized;

  /// Get currently loaded effect ID
  String? get currentEffect => _currentEffect;

  /// Stream for initialization status updates
  Stream<bool> get initializationStream => _initializationController.stream;

  /// Stream for effect change updates
  Stream<String> get effectChangeStream => _effectChangeController.stream;

  /// Stream for error updates
  Stream<String> get errorStream => _errorController.stream;

  /// Initialize DeepAR with platform-specific API keys
  /// Returns true if initialization succeeds, false otherwise
  Future<bool> initialize() async {
    if (_isInitialized) {
      debugPrint('DeepAR already initialized');
      return true;
    }

    try {
      debugPrint('Initializing DeepAR...');

      // Check camera permission (no request - use PermissionHelper from caller)
      final cameraStatus = await Permission.camera.status;
      if (!cameraStatus.isGranted &&
          !cameraStatus.isLimited &&
          !cameraStatus.isProvisional) {
        final errorMsg = 'Camera permission denied';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
        return false;
      }

      // Create DeepAR controller
      _controller = DeepArControllerPlus();

      // Initialize with API keys (platform-specific)
      final result = await _controller!.initialize(
        androidLicenseKey:
            "a421e5451660214da1f26716aad69514545fb4ce892f98276c68f8421c06c59d861c871121177350",
        iosLicenseKey:
            "d96ded4d94dde3f10fbe5ae153f9dfa00581f9abf463902feed53afeb24af86a7f33cda570c93e35",
        resolution: Resolution.medium,
      );

      if (!result.success) {
        final errorMsg = 'DeepAR initialization failed: ${result.message}';
        debugPrint('DeepAR: $errorMsg');
        _errorController.add(errorMsg);
        return false;
      }

      _isInitialized = true;
      _initializationController.add(true);
      debugPrint('DeepAR initialized successfully');
      return true;
    } catch (e) {
      final errorMsg = 'DeepAR initialization error: $e';
      debugPrint('DeepAR: $errorMsg');
      _errorController.add(errorMsg);
      return false;
    }
  }

  /// Load an AR effect by effect ID
  /// Uses the effect mapping from DeepAREffects
  Future<void> loadEffect(String effectId) async {
    if (!_isInitialized || _controller == null) {
      final errorMsg = 'DeepAR not initialized';
      debugPrint('DeepAR: $errorMsg');
      _errorController.add(errorMsg);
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
        // Clear effect (none selected) - switch to empty/null effect
        debugPrint('DeepAR: Clearing effect');
        // Note: DeepArControllerPlus doesn't have clearEffect, just switch to empty
        _currentEffect = null;
        _effectChangeController.add('none');
        return;
      }

      // Load effect from assets
      debugPrint('DeepAR: Loading effect $effectId from $effectPath');
      await _controller!.switchEffect(effectPath);
      _currentEffect = effectId;
      _effectChangeController.add(effectId);
      debugPrint('DeepAR: Effect loaded successfully');
    } catch (e) {
      final errorMsg = 'Failed to load effect $effectId: $e';
      debugPrint('DeepAR: $errorMsg');
      _errorController.add(errorMsg);
    }
  }

  /// Switch to a different effect
  /// Convenience method that calls loadEffect
  Future<void> switchEffect(String effectId) async {
    await loadEffect(effectId);
  }

  /// Clear the currently active effect
  Future<void> clearEffect() async {
    await loadEffect('none');
  }

  /// Take a snapshot of the current AR view
  /// Returns a File containing the captured image, or null on failure
  Future<File?> takeSnapshot() async {
    if (!_isInitialized || _controller == null) {
      final errorMsg = 'DeepAR not initialized';
      debugPrint('DeepAR: $errorMsg');
      _errorController.add(errorMsg);
      return null;
    }

    try {
      debugPrint('DeepAR: Taking snapshot...');

      // Take screenshot using DeepAR - returns File directly
      final file = await _controller!.takeScreenshot();

      debugPrint('DeepAR: Snapshot saved successfully');
      return file;
    } catch (e) {
      final errorMsg = 'Error taking snapshot: $e';
      debugPrint('DeepAR: $errorMsg');
      _errorController.add(errorMsg);
      return null;
    }
  }

  /// Check if video recording is in progress
  bool get isRecording => _isRecording;

  /// Start video recording with AR effects applied
  Future<bool> startRecording() async {
    if (!_isInitialized || _controller == null) {
      final errorMsg = 'DeepAR not initialized';
      debugPrint('DeepAR: $errorMsg');
      _errorController.add(errorMsg);
      return false;
    }

    // If our flag says recording is in progress, stop it first
    if (_isRecording) {
      debugPrint('DeepAR: Recording already in progress (flag), stopping first...');
      try {
        await _controller!.stopVideoRecording();
        _isRecording = false;
        debugPrint('DeepAR: Previous recording stopped');
        // Add a small delay to ensure recording is fully stopped
        await Future.delayed(const Duration(milliseconds: 300));
      } catch (e) {
        debugPrint('DeepAR: Error stopping previous recording: $e');
        // Reset flag anyway and continue to try starting a new recording
        _isRecording = false;
        // Add a small delay before retrying
        await Future.delayed(const Duration(milliseconds: 300));
      }
    }

    try {
      debugPrint('DeepAR: Starting video recording');
      await _controller!.startVideoRecording();
      _isRecording = true;
      debugPrint('DeepAR: Video recording started');
      return true;
    } catch (e) {
      final errorStr = e.toString().toLowerCase();
      // Handle case where native SDK has recording in progress but our flag is out of sync
      if (errorStr.contains('already in progress') ||
          errorStr.contains('recording in progress')) {
        debugPrint('DeepAR: Native SDK reports recording already in progress, syncing state');
        _isRecording = true;
        return true;
      }
      final errorMsg = 'Error starting recording: $e';
      debugPrint('DeepAR: $errorMsg');
      _errorController.add(errorMsg);
      _isRecording = false;
      return false;
    }
  }

  /// Stop video recording and return the video file path
  /// Returns the path to the recorded video file, or null on failure
  Future<String?> stopRecording() async {
    if (!_isInitialized || _controller == null) {
      final errorMsg = 'DeepAR not initialized';
      debugPrint('DeepAR: $errorMsg');
      _errorController.add(errorMsg);
      return null;
    }

    // Always try to stop recording even if our flag says not recording
    // This handles state mismatch between our flag and native SDK
    try {
      debugPrint('DeepAR: Stopping video recording (isRecording flag: $_isRecording)');
      final file = await _controller!.stopVideoRecording();
      _isRecording = false;
      debugPrint('DeepAR: Video recording stopped, file path: ${file.path}');
      return file.path;
    } catch (e) {
      final errorStr = e.toString().toLowerCase();
      // If native SDK says no recording in progress, just reset our flag
      if (errorStr.contains('no recording') ||
          errorStr.contains('not recording')) {
        debugPrint('DeepAR: Native SDK reports no recording in progress, syncing state');
        _isRecording = false;
        return null;
      }
      final errorMsg = 'Error stopping recording: $e';
      debugPrint('DeepAR: $errorMsg');
      _errorController.add(errorMsg);
      _isRecording = false; // Reset flag even on error
      return null;
    }
  }

  /// Switch between front and back camera
  /// Note: Camera switching functionality may need to be implemented
  /// through platform channels if not available in current API version
  Future<void> switchCamera() async {
    if (!_isInitialized || _controller == null) {
      final errorMsg = 'DeepAR not initialized';
      debugPrint('DeepAR: $errorMsg');
      _errorController.add(errorMsg);
      return;
    }

    try {
      debugPrint('DeepAR: Camera switching not yet implemented in current API');
      // TODO: Implement camera switching when available in deepar_flutter_plus API
      _errorController.add('Camera switching not yet supported');
    } catch (e) {
      final errorMsg = 'Error switching camera: $e';
      debugPrint('DeepAR: $errorMsg');
      _errorController.add(errorMsg);
    }
  }

  /// Dispose of DeepAR resources
  /// Should be called when AR mode is exited
  Future<void> dispose() async {
    try {
      debugPrint('DeepAR: Disposing resources');

      // Stop any ongoing recording before disposing
      if (_isRecording && _controller != null) {
        try {
          debugPrint('DeepAR: Stopping ongoing recording before dispose');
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
      _isRecording = false;

      // Close old stream controllers
      await _initializationController.close();
      await _effectChangeController.close();
      await _errorController.close();

      // Recreate stream controllers for next use
      _initializationController = StreamController<bool>.broadcast();
      _effectChangeController = StreamController<String>.broadcast();
      _errorController = StreamController<String>.broadcast();

      debugPrint('DeepAR: Resources disposed');
    } catch (e) {
      debugPrint('Error disposing DeepAR: $e');
    }
  }

  /// Reset the service to initial state
  /// Useful for testing or when you want to reinitialize
  Future<void> reset() async {
    await dispose();
    _instance = null;
  }
}
