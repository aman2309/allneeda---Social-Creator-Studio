import 'package:flutter/foundation.dart';

import '../../data/models/offline_media_item.dart';
import '../../data/services/offline_media_storage_service.dart';

class OfflineMediaProvider extends ChangeNotifier {
  OfflineMediaProvider() {
    _load();
  }

  final OfflineMediaStorageService _storage =
      OfflineMediaStorageService.instance;

  List<OfflineMediaItem> _items = [];
  bool _isLoading = false;
  String? _error;

  List<OfflineMediaItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> _load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _storage.getAllOfflineMedia();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => _load();

  Future<bool> isSavedForOffline(int realPostId) async {
    return _storage.isSavedForOffline(realPostId);
  }

  Future<bool> removeFromOffline(String id) async {
    final ok = await _storage.removeFromOffline(id);
    if (ok) await _load();
    return ok;
  }

  Future<bool> removeByRealPostId(int realPostId) async {
    final ok = await _storage.removeByRealPostId(realPostId);
    if (ok) await _load();
    return ok;
  }
}
