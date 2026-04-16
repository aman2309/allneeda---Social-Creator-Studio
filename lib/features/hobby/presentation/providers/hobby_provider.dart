import 'package:flutter/foundation.dart';

import '../../data/datasources/hobby_remote_data_source.dart';
import '../../data/models/hobby_model.dart';

/// Provider for hobby operations
class HobbyProvider extends ChangeNotifier {
  HobbyProvider(this._dataSource);

  final HobbyRemoteDataSource _dataSource;

  List<HobbyModel> _allHobbies = [];
  bool _isLoading = false;
  String? _error;

  List<HobbyModel> get allHobbies => List.unmodifiable(_allHobbies);
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load all hobbies from API
  Future<void> loadHobbies() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allHobbies = await _dataSource.getAllHobbies();
    } catch (e) {
      _error = e.toString();
      _allHobbies = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get hobbies filtered by search query (case-insensitive)
  List<HobbyModel> getHobbiesMatching(String query) {
    if (query.trim().isEmpty) return _allHobbies;
    final lower = query.trim().toLowerCase();
    return _allHobbies
        .where((h) => h.name.toLowerCase().contains(lower))
        .toList();
  }
}
