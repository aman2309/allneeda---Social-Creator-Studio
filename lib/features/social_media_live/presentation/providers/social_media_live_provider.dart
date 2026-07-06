import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/invite_live_guest_request.dart';
import 'package:mr_amani_customer_app/features/social_media_live/data/models/live_stats_model.dart';
import 'package:mr_amani_customer_app/features/social_media_live/data/models/live_viewer_model.dart';

import '../../../../core/error/exceptions.dart';
import '../../data/datasources/social_media_live_remote_data_source.dart';
import '../../domain/entities/social_media_live.dart';

/// Provider for social media live streams
class SocialMediaLiveProvider extends ChangeNotifier {
  SocialMediaLiveProvider(this._dataSource);

  final SocialMediaLiveRemoteDataSource _dataSource;

  bool _isLoading = false;
  bool _isInviting = false;

  bool get isInviting => _isInviting;
  String? _error;
  List<SocialMediaLive> _liveStreams = [];
  int _currentPage = 1;
  bool _hasMore = true;


  List<LiveViewerModel> _viewers = [];
  List<LiveViewerModel> _filteredViewers = [];

  bool _isViewerLoading = false;
  bool _isRemovingViewer = false;

  List<LiveViewerModel> get viewers => _filteredViewers;

  bool get isViewerLoading => _isViewerLoading;

  bool get isRemovingViewer => _isRemovingViewer;

  LiveStatsModel? _liveStats;

  bool _isStatsLoading = false;

  LiveStatsModel? get liveStats => _liveStats;

  bool get isStatsLoading => _isStatsLoading;

  int get viewerCount => _liveStats?.viewerCount ?? 0;

  String get liveDuration => _liveStats?.duration ?? "00:00:00";

  GiftGoalModel? get giftGoal => _liveStats?.giftGoal;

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


  Future<bool> inviteGuests({
    required String liveId,
    required List<String> userIds,
  }) async {
    if (_isInviting) return false;

    _isInviting = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _dataSource.inviteLiveGuests(
        liveId: liveId,
        request: InviteLiveGuestRequestModel(
          userIds: userIds,
        ),
      );

      _isInviting = false;
      notifyListeners();

      debugPrint("Invite Success : ${response.message}");

      return response.success;
    } on ServerException catch (e) {

      _error = e.message;
      _isInviting = false;
      notifyListeners();

      return false;

    } on NetworkException catch (e) {

      _error = e.message;
      _isInviting = false;
      notifyListeners();

      return false;

    } catch (e) {

      _error = e.toString();
      _isInviting = false;
      notifyListeners();

      return false;

    }

  }


  Future<void> getLiveAudience(
      String liveId,
      ) async {
    _isViewerLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _dataSource.getLiveAudience(
        liveId,
      );

      _viewers = List.from(response.data);
      _filteredViewers = List.from(response.data);

    } on ServerException catch (e) {

      _error = e.message;

    } on NetworkException catch (e) {

      _error = e.message;

    } catch (e) {

      _error = e.toString();

    }

    _isViewerLoading = false;
    notifyListeners();
  }

  void searchViewer(
      String keyword,
      ) {
    if (keyword.trim().isEmpty) {

      _filteredViewers = List.from(_viewers);

    } else {

      final search = keyword.toLowerCase();

      _filteredViewers = _viewers.where((viewer) {

        return viewer.user.fullName
            .toLowerCase()
            .contains(search);

      }).toList();
    }

    notifyListeners();
  }
  Future<bool> removeLiveAudience({
    required String liveId,
    required String userId,
  }) async {

    _isRemovingViewer = true;
    notifyListeners();

    try {

      await _dataSource.removeLiveAudience(
        liveId: liveId,
        userId: userId,
      );


      _viewers.removeWhere(
            (e) => e.userId == userId,
      );

      _filteredViewers.removeWhere(
            (e) => e.userId == userId,
      );
      await Future.wait([
        getLiveAudience(liveId),
        getLiveStats(liveId),
      ]);

      _isRemovingViewer = false;
      notifyListeners();

      return true;

    } on ServerException catch (e) {

      _error = e.message;

    } on NetworkException catch (e) {

      _error = e.message;

    } catch (e) {

      _error = e.toString();

    }

    _isRemovingViewer = false;
    notifyListeners();

    return false;
  }
  void clearViewerList() {

    _viewers.clear();

    _filteredViewers.clear();
    _liveStats = null;

    notifyListeners();
  }
  // Future<void> getLiveStats(
  //     String liveId,
  //     ) async {
  //   _isStatsLoading = true;
  //   notifyListeners();
  //
  //   try {
  //     final response = await _dataSource.getLiveStats(
  //       liveId,
  //     );
  //
  //     _liveStats = response.data;
  //   } on ServerException catch (e) {
  //     _error = e.message;
  //   } on NetworkException catch (e) {
  //     _error = e.message;
  //   } catch (e) {
  //     _error = e.toString();
  //   }
  //
  //   _isStatsLoading = false;
  //   notifyListeners();
  // }
  Future<void> getLiveStats(String liveId) async {
    _isStatsLoading = true;
    notifyListeners();

    try {
      final response = await _dataSource.getLiveStats(liveId);

      debugPrint("========== LIVE STATS ==========");
      debugPrint("Old Count : ${_liveStats?.viewerCount}");
      debugPrint("New Count : ${response.data.viewerCount}");

      _liveStats = response.data;

      debugPrint("Provider Count : ${_liveStats?.viewerCount}");

      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }

    _isStatsLoading = false;
    notifyListeners();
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
