import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/live/data/models/live_socket_events.dart';
import 'package:mr_amani_customer_app/features/live/data/services/live_socket_service.dart';
import '../../domain/repositories/live_repository.dart';
import '../../domain/entities/guest_request.dart';
import '../../domain/entities/invite_guest.dart';
import '../../domain/entities/moderator_control.dart';
import '../../domain/entities/moderator.dart';
import '../../domain/entities/live_stats.dart';
import '../../domain/entities/live_viewer.dart';
import '../../domain/entities/social_media_live.dart';
import '../../domain/entities/live_settings.dart';
import '../../data/models/live_comment_settings_request_model.dart';
import '../../../../core/error/exceptions.dart';

/// Provider for social media live streams
class SocialMediaLiveProvider extends ChangeNotifier {
  SocialMediaLiveProvider(this._repository, this._socketService);

  final SocialMediaLiveRepository _repository;
  final LiveSocketService _socketService;

  StreamSubscription? _statsSub;
  StreamSubscription? _viewerJoinedSub;
  StreamSubscription? _viewerLeftSub;
  StreamSubscription? _liveEndedSub;
  StreamSubscription? _connectionSub;

  String? _activeLiveId;
  LiveSocketConnectionState _connectionState = LiveSocketConnectionState.disconnected;
  LiveSocketConnectionState get connectionState => _connectionState;

  bool _isLoading = false;
  bool _isInviting = false;

  bool get isInviting => _isInviting;
  String? _error;
  List<SocialMediaLive> _liveStreams = [];
  int _currentPage = 1;
  bool _hasMore = true;

  List<LiveViewer> _viewers = [];
  List<LiveViewer> _filteredViewers = [];

  bool _isViewerLoading = false;
  bool _isRemovingViewer = false;

  List<LiveViewer> get viewers => _filteredViewers;

  bool get isViewerLoading => _isViewerLoading;

  bool get isRemovingViewer => _isRemovingViewer;

  LiveStats? _liveStats;

  bool _isStatsLoading = false;

  LiveStats? get liveStats => _liveStats;

  bool get isStatsLoading => _isStatsLoading;

  int get viewerCount => _liveStats?.viewerCount ?? 0;

  String get liveDuration => _liveStats?.duration ?? "00:00:00";

  GiftGoal? get giftGoal => _liveStats?.giftGoal;

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<SocialMediaLive> get liveStreams => _liveStreams;
  bool get hasMore => _hasMore;

  //=====================================================
  // INVITE GUEST
  //=====================================================

  List<InviteGuest> _inviteGuests = [];

  List<InviteGuest> _filteredInviteGuests = [];

  List<InviteGuest> get inviteGuests => _filteredInviteGuests;

  bool _inviteGuestLoading = false;

  bool get inviteGuestLoading => _inviteGuestLoading;

  Set<String> _selectedGuestIds = {};

  Set<String> get selectedGuestIds => _selectedGuestIds;

  bool _sendingInvite = false;

  bool get sendingInvite => _sendingInvite;

  //=====================================================
  // REQUEST TAB
  //=====================================================

  List<GuestRequest> _guestRequests = [];

  List<GuestRequest> get guestRequests => _guestRequests;

  bool _requestLoading = false;

  bool get requestLoading => _requestLoading;

  String? _processingRequestUserId;

  String? get processingRequestUserId => _processingRequestUserId;

  //=====================================================
  // MODERATOR
  //=====================================================

  List<Moderator> _moderators = [];

  List<Moderator> get moderators => _moderators;

  List<Moderator> _addMoreModerators = [];

  List<Moderator> get addMoreModerators => _addMoreModerators;

  bool _moderatorLoading = false;

  bool get moderatorLoading => _moderatorLoading;

  String? _moderatorActionUserId;

  String? get moderatorActionUserId => _moderatorActionUserId;

  //=====================================================
  // MODERATOR CONTROLS
  //=====================================================

  ModeratorControl? _moderatorControls;

  ModeratorControl? get moderatorControls => _moderatorControls;

  bool _controlsLoading = false;

  bool get controlsLoading => _controlsLoading;

  bool _updatingControls = false;

  bool get updatingControls => _updatingControls;

  //=====================================================
  // COMMENT SETTING
  //=====================================================

  bool _isUpdatingLiveSettings = false;

  bool get isUpdatingLiveSettings => _isUpdatingLiveSettings;

  //=====================================================
  // SEARCH
  //=====================================================

  Timer? _searchDebounce;

  //=====================================================
  // SOCKET INTEGRATION
  //=====================================================

  Future<void> initSocket({
    required String baseUrl,
    required String accessToken,
  }) async {
    await _socketService.connect(baseUrl: baseUrl, accessToken: accessToken);
    _connectionSub?.cancel();
    _connectionSub = _socketService.connectionStatus.listen((status) {
      _connectionState = status;
      notifyListeners();
    });
  }

  StreamSubscription? _viewerMutedSub;

  Future<void> joinLiveRoom(String liveId) async {
    if (_activeLiveId == liveId && _connectionState == LiveSocketConnectionState.connected) {
      debugPrint('[LIVE_PROVIDER] Already joined and connected to live room: $liveId');
      return;
    }

    if (_activeLiveId != null && _activeLiveId != liveId) {
      await leaveLiveRoom();
    }

    _activeLiveId = liveId;
    _error = null;
    debugPrint('[LIVE_PROVIDER] Joining live room: $liveId');

    // Subscribe to events (only once per join request)
    _cancelSocketSubscriptions();
    _setupSocketSubscriptions(liveId);

    // Verify live status with REST API to keep list in sync
    try {
      final latestLive = await _repository.getSocialMediaLive(liveId);
      final index = _liveStreams.indexWhere(
        (s) => s.id == liveId || s.socialMediaLiveId.toString() == liveId,
      );
      if (index != -1) {
        _liveStreams[index] = latestLive;
        notifyListeners();
      }

      if (!latestLive.status) {
        _error = "Live has ended";
        notifyListeners();
        return; // Don't even try to join socket if it's already ended
      }
    } catch (e) {
      debugPrint('[LIVE_PROVIDER] Failed to verify live status: $e');
      // If we get a 404 or similar, it means the live is definitely gone
      if (e.toString().toLowerCase().contains('not found') ||
          e.toString().toLowerCase().contains('404')) {
        final index = _liveStreams.indexWhere(
          (s) => s.id == liveId || s.socialMediaLiveId.toString() == liveId,
        );
        if (index != -1) {
          _liveStreams[index] = _liveStreams[index].copyWith(status: false);
          notifyListeners();
        }
        _error = "Live has ended";
        notifyListeners();
        return;
      }
    }

    final ack = await _socketService.joinLive(liveId: liveId);
    debugPrint('[LIVE_PROVIDER] Join result: success=${ack.success} message=${ack.message}');
    
    if (!ack.success && ack.message.toLowerCase().contains('end')) {
      _error = "Live has ended";
      // Update status in list as well
      final index = _liveStreams.indexWhere(
        (s) => s.id == liveId || s.socialMediaLiveId.toString() == liveId,
      );
      if (index != -1) {
        _liveStreams[index] = _liveStreams[index].copyWith(status: false);
      }
      notifyListeners();
    }
  }

  void _setupSocketSubscriptions(String liveId) {
    _statsSub = _socketService.stats.listen((event) {
      _liveStats = LiveStats(
        viewerCount: event.viewerCount,
        duration: event.duration,
        giftGoal: event.giftGoal,
      );
      notifyListeners();
    });

    _viewerJoinedSub = _socketService.viewerJoined.listen((event) {
      final exists = _viewers.any((v) => v.userId == event.userId);
      if (!exists) {
        final newViewer = LiveViewer(
          id: 'temp_${event.userId}',
          userId: event.userId,
          status: 'active',
          isMuted: false,
          joinedAt: DateTime.now(),
          user: LiveViewerUser(
            id: event.userId,
            firstName: event.firstName,
            lastName: event.lastName,
            email: '',
            userId: int.tryParse(event.userId) ?? 0,
          ),
        );
        _viewers.add(newViewer);
        _filteredViewers = List.from(_viewers);
        notifyListeners();
      }
    });

    _viewerLeftSub = _socketService.viewerLeft.listen((userId) {
      _viewers.removeWhere((v) => v.userId == userId);
      _filteredViewers = List.from(_viewers);
      notifyListeners();
    });

    _viewerMutedSub = _socketService.viewerMuted.listen((event) {
      final index = _viewers.indexWhere((v) => v.userId == event.userId);
      if (index != -1) {
        final v = _viewers[index];
        _viewers[index] = LiveViewer(
          id: v.id,
          userId: v.userId,
          status: v.status,
          isMuted: event.isMuted,
          joinedAt: v.joinedAt,
          leftAt: v.leftAt,
          user: v.user,
        );
        _filteredViewers = List.from(_viewers);
        notifyListeners();
      }
    });

    _liveEndedSub = _socketService.liveEnded.listen((event) {
      // 1. Update the stream status in the cached list if it exists
      bool updated = false;
      final index = _liveStreams.indexWhere(
        (s) => s.id == event.liveId || s.socialMediaLiveId.toString() == event.liveId,
      );
      if (index != -1) {
        _liveStreams[index] = _liveStreams[index].copyWith(status: false);
        updated = true;
      }

      if (event.liveId == _activeLiveId) {
        _error = "Live has ended";
        updated = true;
      }

      if (updated) {
        notifyListeners();
      }
    });
  }

  void _cancelSocketSubscriptions() {
    _statsSub?.cancel();
    _viewerJoinedSub?.cancel();
    _viewerLeftSub?.cancel();
    _viewerMutedSub?.cancel();
    _liveEndedSub?.cancel();

    _statsSub = null;
    _viewerJoinedSub = null;
    _viewerLeftSub = null;
    _viewerMutedSub = null;
    _liveEndedSub = null;
  }

  Future<void> leaveLiveRoom() async {
    debugPrint('[LIVE_PROVIDER] Leaving live room: $_activeLiveId');
    await _socketService.leaveLive();
    _activeLiveId = null;
    _cancelSocketSubscriptions();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    leaveLiveRoom();
    _connectionSub?.cancel();
    super.dispose();
  }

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
      final response = await _repository.getAllSocialMediaLives(
        page: page,
        limit: limit,
      );

      if (refresh || page == 1) {
        _liveStreams = response.data;
      } else {
        _liveStreams = [..._liveStreams, ...response.data];
      }

      _currentPage = response.currentPage;
      _hasMore = response.hasMore;
      _isLoading = false;

      debugPrint(
        'SocialMediaLiveProvider: Loaded ${response.data.length} live streams',
      );
      debugPrint('  - Total: ${_liveStreams.length}');
      debugPrint('  - Has more: $_hasMore');
    } catch (e) {
      debugPrint('SocialMediaLiveProvider: error - $e');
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
      final success = await _repository.inviteLiveGuests(
        liveId: liveId,
        userIds: userIds,
      );

      _isInviting = false;
      notifyListeners();

      return success;
    } catch (e) {
      if (e is ServerException) {
        _error = e.message;
      } else if (e is NetworkException) {
        _error = e.message;
      } else {
        _error = e.toString();
      }
      _isInviting = false;
      notifyListeners();

      return false;
    }
  }

  Future<void> getLiveAudience(String liveId) async {
    _isViewerLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _repository.getLiveAudience(liveId);

      _viewers = List.from(data);
      _filteredViewers = List.from(data);
    } catch (e) {
      _error = e.toString();
    }

    _isViewerLoading = false;
    notifyListeners();
  }

  void searchViewer(String keyword) {
    if (keyword.trim().isEmpty) {
      _filteredViewers = List.from(_viewers);
    } else {
      final search = keyword.toLowerCase();

      _filteredViewers = _viewers.where((viewer) {
        return viewer.user.fullName.toLowerCase().contains(search);
      }).toList();
    }

    notifyListeners();
  }

  Future<bool> removeLiveAudience({
    required String liveId,
    required String userId,
  }) async {
    _isRemovingViewer = true;
    _error = null; // Clear any previous error
    notifyListeners();

    try {
      try {
        await _repository.removeLiveAudience(liveId: liveId, userId: userId);
      } catch (e) {
        // If the user is already not in the live session, we ignore the error
        // to avoid showing a confusing error snackbar to the host.
        if (!e.toString().toLowerCase().contains("user not found in this live session")) {
          rethrow;
        }
      }

      _viewers.removeWhere((e) => e.userId == userId);

      _filteredViewers.removeWhere((e) => e.userId == userId);
      await Future.wait([getLiveAudience(liveId), getLiveStats(liveId)]);

      _isRemovingViewer = false;
      notifyListeners();

      return true;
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
    _moderatorControls = null;

    notifyListeners();
  }

  Future<void> getLiveStats(String liveId) async {
    _isStatsLoading = true;
    notifyListeners();

    try {
      final data = await _repository.getLiveStats(liveId);

      debugPrint("========== LIVE STATS ==========");
      debugPrint("Old Count : ${_liveStats?.viewerCount}");
      debugPrint("New Count : ${data.viewerCount}");

      _liveStats = data;

      debugPrint("Provider Count : ${_liveStats?.viewerCount}");

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      // If we get an error fetching stats (like 404 or specific message), 
      // it's highly likely the live has ended.
      if (e.toString().toLowerCase().contains('not found') || 
          e.toString().toLowerCase().contains('end')) {
        final index = _liveStreams.indexWhere(
          (s) => s.id == liveId || s.socialMediaLiveId.toString() == liveId,
        );
        if (index != -1) {
          _liveStreams[index] = _liveStreams[index].copyWith(status: false);
        }
      }
    }

    _isStatsLoading = false;
    notifyListeners();
  }

  void toggleGuestSelection(String userId) {
    if (_selectedGuestIds.contains(userId)) {
      _selectedGuestIds.remove(userId);
    } else {
      _selectedGuestIds.add(userId);
    }

    notifyListeners();
  }

  void selectAllGuests() {
    if (_selectedGuestIds.length == _inviteGuests.length) {
      _selectedGuestIds.clear();
    } else {
      _selectedGuestIds = _inviteGuests.map((e) => e.id).toSet();
    }

    notifyListeners();
  }

  bool isGuestSelected(String id) {
    return _selectedGuestIds.contains(id);
  }

  void clearGuestSelection() {
    _selectedGuestIds.clear();
    _moderatorControls = null;

    notifyListeners();
  }

  void searchModerator({required String liveId, required String keyword}) {
    _searchDebounce?.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      getModerators(liveId: liveId, search: keyword);
    });
  }

  Future<void> getInviteGuestList({required String liveId}) async {
    _inviteGuestLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _repository.getInviteGuestList(liveId: liveId);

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

  Future<bool> sendGuestInvites({required String liveId}) async {
    if (_selectedGuestIds.isEmpty) {
      return false;
    }

    _sendingInvite = true;
    notifyListeners();

    try {
      await _repository.inviteLiveGuests(
        liveId: liveId,
        userIds: _selectedGuestIds.toList(),
      );

      _selectedGuestIds.clear();

      await getInviteGuestList(liveId: liveId);

      _sendingInvite = false;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString();
    }

    _sendingInvite = false;
    notifyListeners();

    return false;
  }

  void searchInviteGuest(String keyword) {
    if (keyword.trim().isEmpty) {
      _filteredInviteGuests = List.from(_inviteGuests);
    } else {
      final search = keyword.toLowerCase();

      _filteredInviteGuests = _inviteGuests.where((guest) {
        return guest.fullName.toLowerCase().contains(search) ||
            (guest.email ?? "").toLowerCase().contains(search);
      }).toList();
    }

    notifyListeners();
  }

  Future<void> getGuestRequests({required String liveId}) async {
    _requestLoading = true;
    notifyListeners();

    try {
      _guestRequests = await _repository.getGuestRequests(liveId: liveId);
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
      await _repository.acceptGuestRequest(liveId: liveId, userId: userId);

      // 1. Optimistically remove from local list
      _guestRequests.removeWhere((req) => req.userId == userId);
      _processingRequestUserId = null;
      notifyListeners();

      // 2. Refresh other data in background without waiting (to allow UI to close/update immediately)
      unawaited(getLiveAudience(liveId));
      unawaited(getLiveStats(liveId));
      
      // We don't call getGuestRequests here to avoid fetching stale data from server
      // which often causes the "reappearing" issue due to backend processing lag.

      return true;
    } catch (e) {
      _error = e.toString();
      _processingRequestUserId = null;
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectGuestRequest({
    required String liveId,
    required String userId,
  }) async {
    _processingRequestUserId = userId;
    notifyListeners();

    try {
      await _repository.rejectGuestRequest(liveId: liveId, userId: userId);

      // 1. Optimistically remove from local list
      _guestRequests.removeWhere((req) => req.userId == userId);
      _processingRequestUserId = null;
      notifyListeners();

      // 2. Refresh other data in background
      unawaited(getLiveAudience(liveId));
      unawaited(getLiveStats(liveId));

      return true;
    } catch (e) {
      _error = e.toString();
      _processingRequestUserId = null;
      notifyListeners();
      return false;
    }
  }

  Future<void> getModerators(
      {required String liveId, String? search, bool showLoading = true}) async {
    if (showLoading) {
      _moderatorLoading = true;
      notifyListeners();
    }

    try {
      final response = await _repository.getModerators(
        liveId: liveId,
        search: search,
      );

      _moderators = response.moderators;
      _addMoreModerators = response.addMore;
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
      await _repository.inviteModerator(liveId: liveId, userId: userId);

      await getModerators(liveId: liveId, showLoading: false);

      _moderatorActionUserId = null;
      notifyListeners();

      return true;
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
      await _repository.removeModerator(liveId: liveId, userId: userId);

      await getModerators(liveId: liveId, showLoading: false);

      _moderatorActionUserId = null;
      notifyListeners();

      return true;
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
      _moderatorControls = await _repository.getModeratorControls(
        liveId: liveId,
        userId: userId,
      );
    } catch (e) {
      _error = e.toString();
    }

    _controlsLoading = false;
    notifyListeners();
  }

  Future<bool> updateModeratorControls({
    required String liveId,
    required String userId,
    required ModeratorControl controls,
  }) async {
    _updatingControls = true;
    notifyListeners();

    try {
      await _repository.updateModeratorControls(
        liveId: liveId,
        userId: userId,
        controls: controls,
      );

      _moderatorControls = controls;

      _updatingControls = false;
      notifyListeners();

      return true;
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
      final success = await _repository.updateLiveCommentSettings(
        liveId: liveId,
        settings: LiveSettings(
          allowComments: request.allowComments,
          filterUnkind: request.filterComment.filterUnkind,
          filterCommunityFlagged: request.filterComment.filterCommunityFlagged,
          muteDuration: request.muteDuration,
          blockedKeywords: request.blockedKeywords,
          aboutDescription: request.about.description,
          showIntro: request.about.showIntro,
          allowLiveGift: request.allowLiveGift,
          ranking: request.ranking,
        ),
      );

      _isUpdatingLiveSettings = false;
      notifyListeners();

      return success;
    } catch (e) {
      _error = e.toString();
    }

    _isUpdatingLiveSettings = false;
    notifyListeners();

    return false;
  }

  Future<bool> sendLiveLike({required int liveId, required bool status}) async {
    try {
      return await _repository.sendLiveLike(liveId: liveId, status: status);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> sendLiveComment({
    required int liveId,
    required int commentId,
    required String text,
  }) async {
    try {
      return await _repository.sendLiveComment(
        liveId: liveId,
        commentId: commentId,
        commentText: text,
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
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
