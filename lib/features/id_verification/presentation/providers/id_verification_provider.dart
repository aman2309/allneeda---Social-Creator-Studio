import 'package:flutter/foundation.dart';

import '../../../../core/services/id_verification_service.dart';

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

  // Check if all required data is collected
  bool get isComplete =>
      _selectedIdType != null &&
      _name != null &&
      _frontImagePath != null &&
      _backImagePath != null &&
      _selfiePath != null;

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

  /// Submit ID verification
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
      final result = await IdVerificationService.instance.submitIdVerification(
        name: _name!,
        frontImage: _frontImagePath!,
        backImage: _backImagePath!,
        pic: _selfiePath!,
      );

      if (result['success'] == true) {
        _isSuccess = true;
        _isSubmitting = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'] ?? 'Verification submission failed';
        _isSubmitting = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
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
