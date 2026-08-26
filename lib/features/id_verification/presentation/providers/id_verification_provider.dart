import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/services/id_verification_service.dart';
import '../../../file_upload/domain/usecases/upload_file.dart';

/// Provider for managing ID verification state
class IdVerificationProvider extends ChangeNotifier {
  String? _selectedIdType;
  String? _name;
  String? _frontImagePath;
  String? _backImagePath;
  String? _selfiePath;

  bool _isSubmitting = false;
  String? _errorMessage;
  bool _isSuccess = false;

  // Getters
  String? get selectedIdType => _selectedIdType;
  String? get name => _name;
  String? get frontImagePath => _frontImagePath;
  String? get backImagePath => _backImagePath;
  String? get selfiePath => _selfiePath;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  bool get isSuccess => _isSuccess;

  bool get isIdSectionReady =>
      _frontImagePath != null &&
      _frontImagePath!.isNotEmpty &&
      _backImagePath != null &&
      _backImagePath!.isNotEmpty;

  // Check if all required data is collected (including selfie)
  bool get isComplete =>
      isIdSectionReady && _selfiePath != null && _selfiePath!.isNotEmpty;

  /// Set the selected ID type
  void setIdType(String idType) {
    _selectedIdType = idType;
    notifyListeners();
  }

  /// Set the name on ID
  void setName(String name) {
    _name = name;
    notifyListeners();
  }

  /// Set the front image path
  void setFrontImage(String imagePath) {
    _frontImagePath = imagePath;
    notifyListeners();
  }

  /// Set the back image path
  void setBackImage(String imagePath) {
    _backImagePath = imagePath;
    notifyListeners();
  }

  /// Set the selfie path
  void setSelfie(String imagePath) {
    _selfiePath = imagePath;
    notifyListeners();
  }

  /// Submit ID verification (front, back, and facial [pic] are all required).
  Future<bool> submitVerification() async {
    if (!isComplete) {
      _errorMessage = 'Please complete all verification steps';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();

    try {
      final frontUrl = await _resolveImageUrl(_frontImagePath!);
      final backUrl = await _resolveImageUrl(_backImagePath!);
      final picUrl = await _resolveImageUrl(_selfiePath!);

      if (frontUrl == null || backUrl == null || picUrl == null) {
        _errorMessage = 'Failed to upload verification images';
        _isSubmitting = false;
        notifyListeners();
        return false;
      }

      final result = await IdVerificationService.instance.submitIdVerification(
        name: _name ?? _selectedIdType ?? '',
        frontImage: frontUrl,
        backImage: backUrl,
        pic: picUrl,
      );

      if (result['success'] == true) {
        _isSuccess = true;
        _isSubmitting = false;
        notifyListeners();
        return true;
      }

      _errorMessage = result['message'] ?? 'Verification submission failed';
      _isSubmitting = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<String?> _resolveImageUrl(String pathOrUrl) async {
    if (pathOrUrl.isEmpty) return null;

    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return pathOrUrl;
    }

    final file = File(pathOrUrl);
    if (!await file.exists()) return null;

    final uploadFile = di.sl<UploadFile>();
    final result = await uploadFile(pathOrUrl);

    return result.fold(
      (_) => null,
      (uploaded) =>
          uploaded.location.isNotEmpty ? uploaded.location : uploaded.url,
    );
  }

  /// Reset all verification data
  void reset() {
    _selectedIdType = null;
    _name = null;
    _frontImagePath = null;
    _backImagePath = null;
    _selfiePath = null;
    _isSubmitting = false;
    _errorMessage = null;
    _isSuccess = false;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
