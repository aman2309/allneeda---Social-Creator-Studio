import 'package:flutter/foundation.dart';

import '../../../../core/error/exceptions.dart';
import '../../data/datasources/social_media_live_remote_data_source.dart';
import '../../domain/entities/social_media_live.dart';

/// Provider for social media live streams
class SocialMediaLiveProvider extends ChangeNotifier {
  SocialMediaLiveProvider(this._dataSource);

  final SocialMediaLiveRemoteDataSource _dataSource;

  bool _isLoading = false;
  String? _error;
  List<SocialMediaLive> _liveStreams = [];
  int _currentPage = 1;
  bool _hasMore = true;

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<SocialMediaLive> get liveStreams => _liveStreams;
  bool get hasMore => _hasMore;

  /// Load live streams from the API
  Future<void> loadLiveStreams({
    int page = 1,
    int limit = 10,
    bool refresh = false,
  }) async {
    if (_isLoading) return;

    if (refresh) {
      _currentPage = 1;
      _liveStreams = [];
      _hasMore = true;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _dataSource.getAllSocialMediaLives(
        page: page,
        limit: limit,
      );

      if (refresh || page == 1) {
        _liveStreams = response.data;
      } else {
        _liveStreams = [..._liveStreams, ...response.data];
      }

      _currentPage = response.pagination.currentPage;
      _hasMore = response.pagination.hasMore;
      _isLoading = false;

      debugPrint(
        'SocialMediaLiveProvider: Loaded ${response.data.length} live streams',
      );
      debugPrint('  - Total: ${_liveStreams.length}');
      debugPrint('  - Has more: $_hasMore');
    } on ServerException catch (e) {
      debugPrint('SocialMediaLiveProvider: Server error - ${e.message}');
      _error = e.message;
      _isLoading = false;
    } on NetworkException catch (e) {
      debugPrint('SocialMediaLiveProvider: Network error - ${e.message}');
      _error = e.message;
      _isLoading = false;
    } catch (e) {
      debugPrint('SocialMediaLiveProvider: Unknown error - $e');
      _error = e.toString();
      _isLoading = false;
    }

    notifyListeners();
  }

  /// Load more live streams (pagination)
  Future<void> loadMore() async {
    if (!_hasMore || _isLoading) return;
    await loadLiveStreams(page: _currentPage + 1);
  }

  /// Refresh live streams
  Future<void> refresh() async {
    await loadLiveStreams(refresh: true);
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear all data
  void clear() {
    _liveStreams = [];
    _currentPage = 1;
    _hasMore = true;
    _error = null;
    notifyListeners();
  }
}
