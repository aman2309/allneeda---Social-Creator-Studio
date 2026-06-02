import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/managers/social_camera_manager.dart';

/// Manager for recording operations (photo capture and video recording)
class SocialRecordingManager {
  SocialRecordingManager(this._cameraManager);

  final SocialCameraManager _cameraManager;
  Timer? _recordingTimer;
  bool _isVideoRecording = false;
  String? _recordedVideoPath;

  bool get isVideoRecording => _isVideoRecording;
  String? get recordedVideoPath => _recordedVideoPath;

  /// Start recording timer
  void startRecordingTimer({
    required ValueChanged<Duration> onDurationUpdate,
  }) {
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      onDurationUpdate(Duration(seconds: timer.tick));
    });
  }

  /// Stop recording timer
  void stopRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
  }

  /// Capture photo using camera plugin
  /// Automatically flips the image horizontally if taken with front camera
  /// Returns the processed File
  Future<File?> capturePhoto({
    GlobalKey? previewKey, // Kept for compatibility but not used
    BuildContext? context, // Kept for compatibility but not used
  }) async {
    final controller = _cameraManager.cameraController;
    if (controller == null || !controller.value.isInitialized) {
      debugPrint('Camera not initialized for photo capture');
      return null;
    }

    try {
      final XFile photoFile = await controller.takePicture();
      final file = File(photoFile.path);
      final isFrontCamera = controller.description.lensDirection ==
          CameraLensDirection.front;

      // Flip image horizontally if taken with front camera
      if (isFrontCamera) {
        try {
          final bytes = await file.readAsBytes();
          final image = img.decodeImage(bytes);
          if (image != null) {
            final flippedImage = img.flipHorizontal(image);
            final flippedBytes = img.encodeJpg(flippedImage);
            await file.writeAsBytes(flippedBytes, flush: true);
            debugPrint('Front camera image flipped horizontally');
          }
        } catch (e) {
          debugPrint('Error flipping front camera image: $e');
          // Continue with original file if flip fails
        }
      }

      return file;
    } catch (e) {
      debugPrint('Failed to capture photo: $e');
      return null;
    }
  }

  /// Start video recording
  Future<bool> startVideoRecording() async {
    final controller = _cameraManager.cameraControllerForVideo;
    if (controller == null || !controller.value.isInitialized) {
      debugPrint('Camera not initialized');
      return false;
    }

    if (_isVideoRecording) return false;

    try {
      await controller.startVideoRecording();
      _isVideoRecording = true;
      return true;
    } catch (e) {
      debugPrint('Failed to start video recording: $e');
      return false;
    }
  }

  /// Stop video recording
  Future<String?> stopVideoRecording() async {
    final controller = _cameraManager.cameraControllerForVideo;
    if (controller == null || !_isVideoRecording) {
      return null;
    }

    try {
      final XFile videoFile = await controller.stopVideoRecording();
      _isVideoRecording = false;
      _recordedVideoPath = videoFile.path;
      return videoFile.path;
    } catch (e) {
      debugPrint('Failed to stop video recording: $e');
      _isVideoRecording = false;
      return null;
    }
  }

  /// Dispose resources
  void dispose() {
    stopRecordingTimer();
  }
}
