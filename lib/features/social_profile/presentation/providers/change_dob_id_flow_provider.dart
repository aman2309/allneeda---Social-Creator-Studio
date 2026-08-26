import 'package:flutter/foundation.dart';

/// ID types for DOB verification flow.
enum DobIdType {
  stateId('State-Issued Identification Card'),
  driversLicense("Driver's License"),
  usPassport('U.S Passport');

  const DobIdType(this.label);
  final String label;
}

/// Holds state for the ID and Selfies DOB change flow.
/// Tracks selected ID type and captured image paths.
class ChangeDobIdFlowProvider extends ChangeNotifier {
  DobIdType? _selectedIdType;
  String? _idFrontPath;
  String? _idBackPath;
  String? _selfiePath;

  DobIdType? get selectedIdType => _selectedIdType;
  String? get idFrontPath => _idFrontPath;
  String? get idBackPath => _idBackPath;
  String? get selfiePath => _selfiePath;

  void setSelectedIdType(DobIdType? type) {
    _selectedIdType = type;
    notifyListeners();
  }

  void setIdFrontPath(String? path) {
    _idFrontPath = path;
    notifyListeners();
  }

  void setIdBackPath(String? path) {
    _idBackPath = path;
    notifyListeners();
  }

  void setSelfiePath(String? path) {
    _selfiePath = path;
    notifyListeners();
  }

  /// Reset all state when flow is completed or cancelled.
  void reset() {
    _selectedIdType = null;
    _idFrontPath = null;
    _idBackPath = null;
    _selfiePath = null;
    notifyListeners();
  }
}
