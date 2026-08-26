import 'package:flutter/foundation.dart';

class AllneedaStudioController extends ChangeNotifier {
  int _selectedIndex = 0;
  bool _showProfilePopup = false;

  int get selectedIndex => _selectedIndex;
  bool get showProfilePopup => _showProfilePopup;

  void changeTab(int index) {
    _selectedIndex = index;
    _showProfilePopup = false;
    notifyListeners();
  }

  void toggleProfilePopup() {
    _showProfilePopup = !_showProfilePopup;
    notifyListeners();
  }

  void closeProfilePopup() {
    if (!_showProfilePopup) return;

    _showProfilePopup = false;
    notifyListeners();
  }

  void backToProfile() {
    _showProfilePopup = false;
    notifyListeners();
  }

  void openProgram(String program) {
    debugPrint('Selected program: $program');
  }
}
