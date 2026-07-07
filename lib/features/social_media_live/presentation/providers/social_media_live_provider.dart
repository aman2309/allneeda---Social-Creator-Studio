import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/guest_request_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/invite_guest_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/invite_live_guest_request.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_comment_settings_request_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/live_comment_settings_response_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/moderator_control_model.dart';
import 'package:mr_amani_customer_app/core/presentation/models/live/moderator_model.dart';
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



  //=====================================================
// INVITE GUEST
//=====================================================

  List<InviteGuestModel> _inviteGuests = [];

  List<InviteGuestModel> _filteredInviteGuests = [];

  List<InviteGuestModel> get inviteGuests =>
      _filteredInviteGuests;

  bool _inviteGuestLoading = false;

  bool get inviteGuestLoading => _inviteGuestLoading;

  Set<String> _selectedGuestIds = {};

  Set<String> get selectedGuestIds => _selectedGuestIds;

  bool _sendingInvite = false;

  bool get sendingInvite => _sendingInvite;


//=====================================================
// REQUEST TAB
//=====================================================

  List<GuestRequestModel> _guestRequests = [];

  List<GuestRequestModel> get guestRequests => _guestRequests;

  bool _requestLoading = false;

  bool get requestLoading => _requestLoading;

  String? _processingRequestUserId;

  String? get processingRequestUserId =>
      _processingRequestUserId;


//=====================================================
// MODERATOR
//=====================================================

  List<ModeratorModel> _moderators = [];

  List<ModeratorModel> get moderators =>
      _moderators;

  List<ModeratorModel> _addMoreModerators = [];

  List<ModeratorModel> get addMoreModerators =>
      _addMoreModerators;

  bool _moderatorLoading = false;

  bool get moderatorLoading =>
      _moderatorLoading;

  String? _moderatorActionUserId;

  String? get moderatorActionUserId =>
      _moderatorActionUserId;


//=====================================================
// MODERATOR CONTROLS
//=====================================================

  ModeratorControlModel? _moderatorControls;

  ModeratorControlModel? get moderatorControls =>
      _moderatorControls;

  bool _controlsLoading = false;

  bool get controlsLoading =>
      _controlsLoading;

  bool _updatingControls = false;

  bool get updatingControls =>
      _updatingControls;


//=====================================================
// COMMENT SETTING
//=====================================================

  bool _isUpdatingLiveSettings = false;

  bool get isUpdatingLiveSettings => _isUpdatingLiveSettings;

  LiveCommentSettingsResponseModel? _liveSettings;

  LiveCommentSettingsResponseModel? get liveSettings => _liveSettings;
//=====================================================
// SEARCH
//=====================================================

  Timer? _searchDebounce;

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


  Future<bool> inviteLiveGuests({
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

    _inviteGuests.clear();

    _filteredInviteGuests.clear();

    _selectedGuestIds.clear();

    notifyListeners();
  }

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

  void toggleGuestSelection(
      String userId,
      ) {

    if (_selectedGuestIds.contains(userId)) {

      _selectedGuestIds.remove(userId);

    } else {

      _selectedGuestIds.add(userId);

    }

    notifyListeners();
  }
  void selectAllGuests() {

    if (_selectedGuestIds.length ==
        _inviteGuests.length) {

      _selectedGuestIds.clear();

    } else {

      _selectedGuestIds = _inviteGuests
          .map((e) => e.id)
          .toSet();

    }

    notifyListeners();
  }

  bool isGuestSelected(
      String id,
      ) {

    return _selectedGuestIds.contains(id);

  }
  void clearGuestSelection() {

    _selectedGuestIds.clear();

    notifyListeners();

  }

  void searchModerator({
    required String liveId,
    required String keyword,
  }) {

    _searchDebounce?.cancel();

    _searchDebounce = Timer(
      const Duration(
        milliseconds: 500,
      ),
          () {

        getModerators(
          liveId: liveId,
          search: keyword,
        );

      },
    );

  }

  // Future<void> getInviteGuestList({
  //   required String liveId,
  // }) async {
  //
  //   _inviteGuestLoading = true;
  //   _error = null;
  //   notifyListeners();
  //
  //   try {
  //
  //     // _inviteGuests = await _dataSource.getInviteGuestList(
  //     //   liveId: liveId,
  //     // );
  //     final response =
  //     await _dataSource.getInviteGuestList(
  //       liveId: liveId,
  //     );
  //
  //     _inviteGuests = List.from(response);
  //
  //     _filteredInviteGuests =
  //         List.from(response);
  //
  //   } on ServerException catch (e) {
  //
  //     _error = e.message;
  //
  //   } on NetworkException catch (e) {
  //
  //     _error = e.message;
  //
  //   } catch (e) {
  //
  //     _error = e.toString();
  //
  //   }
  //
  //   _inviteGuestLoading = false;
  //   notifyListeners();
  // }
  Future<void> getInviteGuestList({
    required String liveId,
  }) async {

    _inviteGuestLoading = true;
    _error = null;
    notifyListeners();

    try {

      final response = await _dataSource.getInviteGuestList(
        liveId: liveId,
      );

      debugPrint("============= INVITE API =============");
      debugPrint("LiveId : $liveId");
      debugPrint("Total : ${response.length}");
      debugPrint(response.toString());

      _inviteGuests = List.from(response);
      _filteredInviteGuests = List.from(response);

    } catch (e) {

      debugPrint(e.toString());

    }

    _inviteGuestLoading = false;
    notifyListeners();
  }

  Future<bool> sendGuestInvites({
    required String liveId,
  }) async {

    if (_selectedGuestIds.isEmpty) {
      return false;
    }

    _sendingInvite = true;
    notifyListeners();

    try {

      await _dataSource.inviteLiveGuests(
        liveId: liveId,
        request: InviteLiveGuestRequestModel(
          userIds: _selectedGuestIds.toList(),
        ),
      );

      _selectedGuestIds.clear();

      await getInviteGuestList(
        liveId: liveId,
      );


      _sendingInvite = false;
      notifyListeners();

      return true;

    } on ServerException catch (e) {

      _error = e.message;

    } on NetworkException catch (e) {

      _error = e.message;

    } catch (e) {

      _error = e.toString();

    }

    _sendingInvite = false;
    notifyListeners();

    return false;
  }

  void searchInviteGuest(
      String keyword,
      ) {

    if (keyword.trim().isEmpty) {

      _filteredInviteGuests =
          List.from(_inviteGuests);

    } else {

      final search =
      keyword.toLowerCase();

      _filteredInviteGuests =
          _inviteGuests.where((guest) {

            return guest.fullName
                .toLowerCase()
                .contains(search) ||

                (guest.email ?? "")
                    .toLowerCase()
                    .contains(search);

          }).toList();

    }

    notifyListeners();

  }
  Future<void> getGuestRequests({
    required String liveId,
  }) async {

    _requestLoading = true;
    notifyListeners();

    try {

      _guestRequests =
      await _dataSource.getGuestRequests(
        liveId: liveId,
      );

    } on ServerException catch (e) {

      _error = e.message;

    } on NetworkException catch (e) {

      _error = e.message;

    } catch (e) {

      _error = e.toString();

    }

    _requestLoading = false;
    notifyListeners();
  }

  Future<bool> acceptGuestRequest({
    required String liveId,
    required String userId,
  }) async {

    _processingRequestUserId = userId;
    notifyListeners();

    try {

      await _dataSource.acceptGuestRequest(
        liveId: liveId,
        userId: userId,
      );

      await Future.wait([

        getGuestRequests(
          liveId: liveId,
        ),

        getLiveAudience(
          liveId,
        ),

        getLiveStats(
          liveId,
        ),

      ]);

      _processingRequestUserId = null;
      notifyListeners();

      return true;

    } on ServerException catch (e) {

      _error = e.message;

    } on NetworkException catch (e) {

      _error = e.message;

    } catch (e) {

      _error = e.toString();

    }

    _processingRequestUserId = null;
    notifyListeners();

    return false;
  }

  Future<bool> rejectGuestRequest({
    required String liveId,
    required String userId,
  }) async {

    _processingRequestUserId = userId;
    notifyListeners();

    try {

      await _dataSource.rejectGuestRequest(
        liveId: liveId,
        userId: userId,
      );

      await Future.wait([

        getGuestRequests(
          liveId: liveId,
        ),

        getLiveAudience(
          liveId,
        ),

        getLiveStats(
          liveId,
        ),

      ]);

      _processingRequestUserId = null;
      notifyListeners();

      return true;

    } on ServerException catch (e) {

      _error = e.message;

    } on NetworkException catch (e) {

      _error = e.message;

    } catch (e) {

      _error = e.toString();

    }

    _processingRequestUserId = null;
    notifyListeners();

    return false;
  }


  Future<void> getModerators({
    required String liveId,
    String? search,
  }) async {

    _moderatorLoading = true;
    notifyListeners();

    try {

      final response =
      await _dataSource.getModerators(
        liveId: liveId,
        search: search,
      );

      _moderators = response.moderators;
      _addMoreModerators = response.addMore;

    } on ServerException catch (e) {

      _error = e.message;

    } on NetworkException catch (e) {

      _error = e.message;

    } catch (e) {

      _error = e.toString();

    }

    _moderatorLoading = false;
    notifyListeners();
  }


  Future<bool> inviteModerator({
    required String liveId,
    required String userId,
  }) async {

    _moderatorActionUserId = userId;
    notifyListeners();

    try {

      await _dataSource.inviteModerator(
        liveId: liveId,
        userId: userId,
      );

      await getModerators(
        liveId: liveId,
      );

      _moderatorActionUserId = null;
      notifyListeners();

      return true;

    } on ServerException catch (e) {

      _error = e.message;

    } on NetworkException catch (e) {

      _error = e.message;

    } catch (e) {

      _error = e.toString();

    }

    _moderatorActionUserId = null;
    notifyListeners();

    return false;
  }

  Future<bool> removeModerator({
    required String liveId,
    required String userId,
  }) async {

    _moderatorActionUserId = userId;
    notifyListeners();

    try {

      await _dataSource.removeModerator(
        liveId: liveId,
        userId: userId,
      );

      await getModerators(
        liveId: liveId,
      );

      _moderatorActionUserId = null;
      notifyListeners();

      return true;

    } on ServerException catch (e) {

      _error = e.message;

    } on NetworkException catch (e) {

      _error = e.message;

    } catch (e) {

      _error = e.toString();

    }

    _moderatorActionUserId = null;
    notifyListeners();

    return false;
  }

  Future<void> getModeratorControls({
    required String liveId,
    required String userId,
  }) async {

    _controlsLoading = true;
    notifyListeners();

    try {

      _moderatorControls =
      await _dataSource.getModeratorControls(
        liveId: liveId,
        userId: userId,
      );

    } on ServerException catch (e) {

      _error = e.message;

    } on NetworkException catch (e) {

      _error = e.message;

    } catch (e) {

      _error = e.toString();

    }

    _controlsLoading = false;
    notifyListeners();
  }

  Future<bool> updateModeratorControls({
    required String liveId,
    required String userId,
    required ModeratorControlModel controls,
  }) async {

    _updatingControls = true;
    notifyListeners();

    try {

      await _dataSource.updateModeratorControls(
        liveId: liveId,
        userId: userId,
        controls: controls,
      );

      _moderatorControls = controls;

      _updatingControls = false;
      notifyListeners();

      return true;

    } on ServerException catch (e) {

      _error = e.message;

    } on NetworkException catch (e) {

      _error = e.message;

    } catch (e) {

      _error = e.toString();

    }

    _updatingControls = false;
    notifyListeners();

    return false;
  }

  Future<bool> updateLiveCommentSettings({
    required String liveId,
    required LiveCommentSettingsRequestModel request,
  }) async {

    if (_isUpdatingLiveSettings) {
      debugPrint("Already updating live settings...");
      return false;
    }

    _isUpdatingLiveSettings = true;
    _error = null;
    notifyListeners();

    try {

      debugPrint("");
      debugPrint("========== PROVIDER UPDATE LIVE SETTINGS ==========");
      debugPrint("LiveId : $liveId");
      debugPrint("Request : ${request.toJson()}");

      final response =
      await _dataSource.updateLiveCommentSettings(
        liveId: liveId,
        request: request,
      );

      _liveSettings = response;

      debugPrint("Success : ${response.message}");

      _isUpdatingLiveSettings = false;
      notifyListeners();

      debugPrint("==============================================");
      debugPrint("");

      return response.success;

    } on ServerException catch (e) {

      debugPrint("");
      debugPrint("SERVER ERROR");
      debugPrint(e.message);
      debugPrint("");

      _error = e.message;

    } on NetworkException catch (e) {

      debugPrint("");
      debugPrint("NETWORK ERROR");
      debugPrint(e.message);
      debugPrint("");

      _error = e.message;

    } catch (e) {

      debugPrint("");
      debugPrint("UNKNOWN ERROR");
      debugPrint(e.toString());
      debugPrint("");

      _error = e.toString();

    }

    _isUpdatingLiveSettings = false;
    notifyListeners();

    return false;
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
  @override
  void dispose() {

    _searchDebounce?.cancel();

    super.dispose();

  }
}
