import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/features/live/data/models/live_comment_settings_request_model.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:provider/provider.dart';
import '../models/social_create_models.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart'
    show EffectItem;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/bring_friends_bottom_sheet.dart'
    show FriendItem;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart'
    show Song;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/ar_objects_bottom_sheet.dart'
    show ArObjectItem;

/// Who can view/join the live. Sent to the backend on live create and on
/// the settings PATCH; enforcement (feed listing, getById, live:join) is
/// server-side per LIVE_SETTINGS_BACKEND_REQUIREMENTS.md. The per-follower
/// allow-list for `private_` (see privateLiveViewerIds below) is still
/// UI-only — the backend cut so far only persists/enforces the 3-way enum.
enum LivePrivacyOption { everyone, followers, private_ }

extension LivePrivacyOptionLabel on LivePrivacyOption {
  String get label => switch (this) {
    LivePrivacyOption.everyone => 'Everyone',
    LivePrivacyOption.followers => 'Followers',
    LivePrivacyOption.private_ => 'Private',
  };

  /// Backend wire value: "everyone" | "followers" | "private".
  String get wireValue => switch (this) {
    LivePrivacyOption.everyone => 'everyone',
    LivePrivacyOption.followers => 'followers',
    LivePrivacyOption.private_ => 'private',
  };
}

LivePrivacyOption livePrivacyFromWire(String? value) => switch (value) {
  'followers' => LivePrivacyOption.followers,
  'private' => LivePrivacyOption.private_,
  _ => LivePrivacyOption.everyone,
};

/// Provider for managing social create page state
class SocialCreateProvider extends ChangeNotifier {
  // Main tab state (0 = Post, 1 = Templates, 2 = Live)
  int _mainTabIndex = 0; // Post is default

  // Mode and UI state (0=60s, 1=15s, 2=Text, 3=Photo, 4=Video, 5=Live, 6=Audio, etc.)
  int _selectedModeIndex = 3; // Photo is default
  bool _isMicExpanded = false;
  bool _isTorchOn = false;
  bool _isCaptured = false;
  int _selectedTemplateCategory = 0; // 0 = Saved, 1 = For Me

  // Recording state
  bool _isRecording = false;
  Duration _recordingDuration = Duration.zero;

  // Text overlay state
  final List<SocialTextOverlayItem> _overlayTexts = [];
  String? _editingOverlayId;
  bool _isDraggingOverlay = false;
  bool _isNearDelete = false;

  // Effect state
  EffectItem? _selectedEffect;
  bool _useDeepARCamera = false;

  // AR mode state
  bool _isArModeActive = false;
  ArObjectItem? _selectedArObject;

  // Live streaming state
  bool _isLiveWithAudio = false;
  bool _isLiveWithVideo = false;
  bool _useRestream =
      false; // Deprecated - kept for compatibility; use useAntMedia
  bool _useAntMedia = false; // true = Ant Media flow, false = Agora flow
  final TextEditingController _liveTitleController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  List<FriendItem> _selectedFriends = [];

  // Music state
  Song? _selectedSong;

  // Vote state
  SocialPostMode _postMode = SocialPostMode.normal;
  VoteState _voteState = const VoteState();

  // Live start loading state
  bool _isStartingLive = false;

  // Getters
  int get mainTabIndex => _mainTabIndex;
  int get selectedModeIndex => _selectedModeIndex;
  bool get isMicExpanded => _isMicExpanded;
  bool get isTorchOn => _isTorchOn;
  bool get isCaptured => _isCaptured;
  int get selectedTemplateCategory => _selectedTemplateCategory;
  bool get isRecording => _isRecording;
  bool get isVoteMode => _postMode == SocialPostMode.vote;
  SocialPostMode get postMode => _postMode;
  VoteState get voteState => _voteState;
  Duration get recordingDuration => _recordingDuration;
  List<SocialTextOverlayItem> get overlayTexts =>
      List.unmodifiable(_overlayTexts);
  String? get editingOverlayId => _editingOverlayId;
  bool get isDraggingOverlay => _isDraggingOverlay;
  bool get isNearDelete => _isNearDelete;
  EffectItem? get selectedEffect => _selectedEffect;
  bool get useDeepARCamera => _useDeepARCamera;
  bool get isArModeActive => _isArModeActive;
  ArObjectItem? get selectedArObject => _selectedArObject;
  bool get isLiveWithAudio => _isLiveWithAudio;
  bool get isLiveWithVideo => _isLiveWithVideo;
  bool get useRestream => _useRestream;
  bool get useAntMedia => _useAntMedia;
  TextEditingController get liveTitleController => _liveTitleController;
  TextEditingController get titleController => _titleController;
  List<FriendItem> get selectedFriends => List.unmodifiable(_selectedFriends);
  Song? get selectedSong => _selectedSong;
  bool get isStartingLive => _isStartingLive;

  /// Max recording duration in seconds for 15s/60s modes (0=60s, 1=15s).
  int get maxRecordingDurationSeconds => _selectedModeIndex == 1 ? 15 : 60;

  // Main tab management
  void setMainTabIndex(int index) {
    if (_mainTabIndex != index) {
      _mainTabIndex = index;
      notifyListeners();
    }
  }

  // Mode management
  void setSelectedModeIndex(int index) {
    if (_selectedModeIndex != index) {
      _selectedModeIndex = index;
      notifyListeners();
    }
  }

  void setMicExpanded(bool expanded) {
    if (_isMicExpanded != expanded) {
      _isMicExpanded = expanded;
      notifyListeners();
    }
  }

  void toggleMicExpanded() {
    setMicExpanded(!_isMicExpanded);
  }

  void setTorchOn(bool on) {
    if (_isTorchOn != on) {
      _isTorchOn = on;
      notifyListeners();
    }
  }

  void toggleTorch() {
    setTorchOn(!_isTorchOn);
  }

  void setCaptured(bool captured) {
    if (_isCaptured != captured) {
      _isCaptured = captured;
      notifyListeners();
    }
  }

  void setSelectedTemplateCategory(int category) {
    if (_selectedTemplateCategory != category) {
      _selectedTemplateCategory = category;
      notifyListeners();
    }
  }

  // Recording management
  void setRecording(bool recording) {
    if (_isRecording != recording) {
      _isRecording = recording;
      notifyListeners();
    }
  }

  void setRecordingDuration(Duration duration) {
    if (_recordingDuration != duration) {
      _recordingDuration = duration;
      notifyListeners();
    }
  }

  // Text overlay management
  void addOverlayText(SocialTextOverlayItem item) {
    _overlayTexts.add(item);
    notifyListeners();
  }

  void updateOverlayText(SocialTextOverlayItem item) {
    final index = _overlayTexts.indexWhere((t) => t.id == item.id);
    if (index != -1) {
      _overlayTexts[index] = item;
      notifyListeners();
    }
  }

  void removeOverlayText(String id) {
    _overlayTexts.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void clearOverlayTexts() {
    _overlayTexts.clear();
    notifyListeners();
  }

  void setEditingOverlayId(String? id) {
    if (_editingOverlayId != id) {
      _editingOverlayId = id;
      notifyListeners();
    }
  }

  void setDraggingOverlay(bool dragging) {
    if (_isDraggingOverlay != dragging) {
      _isDraggingOverlay = dragging;
      notifyListeners();
    }
  }

  void setNearDelete(bool near) {
    if (_isNearDelete != near) {
      _isNearDelete = near;
      notifyListeners();
    }
  }

  // Effect management
  void setSelectedEffect(EffectItem? effect) {
    print('=== SET SELECTED EFFECT ===');
    print('Previous effect: ${_selectedEffect?.id} - ${_selectedEffect?.name}');
    print('New effect: ${effect?.id} - ${effect?.name}');
    if (_selectedEffect != effect) {
      _selectedEffect = effect;
      print('Effect updated, notifying listeners');
      notifyListeners();
    } else {
      print('Effect unchanged');
    }
    print('=== EFFECT SET COMPLETE ===');
  }

  void setUseDeepARCamera(bool use) {
    if (_useDeepARCamera != use) {
      _useDeepARCamera = use;
      notifyListeners();
    }
  }

  void setArModeActive(bool active) {
    if (_isArModeActive != active) {
      _isArModeActive = active;
      if (!active) {
        _selectedArObject = null;
      }
      notifyListeners();
    }
  }

  void setSelectedArObject(ArObjectItem? object) {
    if (_selectedArObject != object) {
      _selectedArObject = object;
      notifyListeners();
    }
  }

  // Live streaming management
  void setLiveWithAudio(bool active) {
    if (_isLiveWithAudio != active) {
      _isLiveWithAudio = active;
      if (active) {
        _isLiveWithVideo = false;
      }
      notifyListeners();
    }
  }

  void setLiveWithVideo(bool active) {
    if (_isLiveWithVideo != active) {
      _isLiveWithVideo = active;
      if (active) {
        _isLiveWithAudio = false;
      }
      notifyListeners();
    }
  }

  void setUseRestream(bool use) {
    if (_useRestream != use) {
      _useRestream = use;
      notifyListeners();
    }
  }

  void setUseAntMedia(bool use) {
    if (_useAntMedia != use) {
      _useAntMedia = use;
      notifyListeners();
    }
  }

  // Live settings persisted for live sessions
  bool _liveAudience18Plus = false;
  bool _liveCaptionsEnabled = false;
  bool _liveGiftsEnabled = true;

  // ===== NEW LIVE SETTINGS =====

  bool _aboutMeEnabled = true;
  bool _rankingEnabled = true;
  bool _allowComments = true;

  bool _filterCommentsEnabled = true;
  bool _filterPotentiallyUnkind = true;
  bool _filterCommunityFlagged = false;

  String _muteDuration = "Entire LIVE";

  bool _potentiallyUnkindComments = true;
  bool _communityFlaggedComments = false;

  bool get potentiallyUnkindComments => _potentiallyUnkindComments;

  bool get communityFlaggedComments => _communityFlaggedComments;

  void setPotentiallyUnkindComments(bool value) {
    _potentiallyUnkindComments = value;
    notifyListeners();
  }

  void setCommunityFlaggedComments(bool value) {
    _communityFlaggedComments = value;
    notifyListeners();
  }

  // ===== CROSS-PLATFORM LIVE (local-only session state; no relay wired up
  // yet — see LIVE_SETTINGS_BACKEND_REQUIREMENTS.md) =====
  bool _crossPostFacebook = false;
  bool _crossPostInstagram = false;
  bool _crossPostTiktok = false;
  bool _crossPostTwitter = false;

  bool get crossPostFacebook => _crossPostFacebook;
  bool get crossPostInstagram => _crossPostInstagram;
  bool get crossPostTiktok => _crossPostTiktok;
  bool get crossPostTwitter => _crossPostTwitter;

  void setCrossPostFacebook(bool v) {
    _crossPostFacebook = v;
    notifyListeners();
  }

  void setCrossPostInstagram(bool v) {
    _crossPostInstagram = v;
    notifyListeners();
  }

  void setCrossPostTiktok(bool v) {
    _crossPostTiktok = v;
    notifyListeners();
  }

  void setCrossPostTwitter(bool v) {
    _crossPostTwitter = v;
    notifyListeners();
  }

  // ===== LIVE PRIVACY (local-only; no backend field yet) =====
  LivePrivacyOption _livePrivacy = LivePrivacyOption.everyone;
  LivePrivacyOption get livePrivacy => _livePrivacy;

  void setLivePrivacy(LivePrivacyOption value) {
    if (_livePrivacy != value) {
      _livePrivacy = value;
      notifyListeners();
    }
  }

  /// Followers allowed to view when livePrivacy is `private_`. UI-only for
  /// now — no backend field to persist/enforce this yet (see
  /// LIVE_SETTINGS_BACKEND_REQUIREMENTS.md).
  Set<String> _privateLiveViewerIds = {};
  Set<String> get privateLiveViewerIds =>
      Set.unmodifiable(_privateLiveViewerIds);

  void setPrivateLiveViewerIds(Set<String> ids) {
    _privateLiveViewerIds = {...ids};
    notifyListeners();
  }

  final List<String> _blockedKeywords = [];

  final TextEditingController blockKeywordController = TextEditingController();

  final TextEditingController _aboutMeController = TextEditingController();

  bool get aboutMeEnabled => _aboutMeEnabled;
  bool get rankingEnabled => _rankingEnabled;
  bool get allowComments => _allowComments;

  bool get filterCommentsEnabled => _filterCommentsEnabled;
  bool get filterPotentiallyUnkind => _filterPotentiallyUnkind;
  bool get filterCommunityFlagged => _filterCommunityFlagged;

  String get muteDuration => _muteDuration;

  List<String> get blockedKeywords => List.unmodifiable(_blockedKeywords);

  TextEditingController get aboutMeController => _aboutMeController;

  /// Camera facing for live: false = back, true = front. Updated when Flip is tapped in practice mode.
  bool _liveUseFrontCamera = false;

  bool get liveAudience18Plus => _liveAudience18Plus;
  bool get liveCaptionsEnabled => _liveCaptionsEnabled;
  bool get liveGiftsEnabled => _liveGiftsEnabled;
  bool get liveUseFrontCamera => _liveUseFrontCamera;

  void setLiveAudience18Plus(bool v) {
    if (_liveAudience18Plus != v) {
      _liveAudience18Plus = v;
      notifyListeners();
    }
  }

  void setLiveCaptionsEnabled(bool v) {
    if (_liveCaptionsEnabled != v) {
      _liveCaptionsEnabled = v;
      notifyListeners();
    }
  }

  void setLiveGiftsEnabled(bool v) {
    if (_liveGiftsEnabled != v) {
      _liveGiftsEnabled = v;
      notifyListeners();
    }
  }

  void setLiveUseFrontCamera(bool v) {
    if (_liveUseFrontCamera != v) {
      _liveUseFrontCamera = v;
      notifyListeners();
    }
  }

  void toggleLiveCameraFacing() {
    _liveUseFrontCamera = !_liveUseFrontCamera;
    notifyListeners();
  }

  void setStartingLive(bool value) {
    if (_isStartingLive != value) {
      _isStartingLive = value;
      notifyListeners();
    }
  }

  void setSelectedFriends(List<FriendItem> friends) {
    _selectedFriends = List.from(friends);
    notifyListeners();
  }

  void addFriend(FriendItem friend) {
    if (!_selectedFriends.any((f) => f.id == friend.id)) {
      _selectedFriends.add(friend);
      notifyListeners();
    }
  }

  void removeFriend(int index) {
    if (index >= 0 && index < _selectedFriends.length) {
      _selectedFriends.removeAt(index);
      notifyListeners();
    }
  }

  void clearSelectedFriends() {
    _selectedFriends.clear();
    notifyListeners();
  }

  // Music management
  void setSelectedSong(Song? song) {
    if (_selectedSong != song) {
      _selectedSong = song;
      notifyListeners();
    }
  }

  void clearSelectedSong() {
    if (_selectedSong != null) {
      _selectedSong = null;
      notifyListeners();
    }
  }

  // Vote management
  void setPostMode(SocialPostMode mode) {
    if (_postMode != mode) {
      _postMode = mode;
      if (mode == SocialPostMode.vote) {
        _voteState = _voteState.copyWith(enabled: true);
      } else {
        _voteState = _voteState.copyWith(enabled: false);
      }
      notifyListeners();
    }
  }

  void updateVoteState(VoteState newState) {
    _voteState = newState;
    notifyListeners();
  }

  void setVoteQuestion(String question) {
    _voteState = _voteState.copyWith(question: question);
    notifyListeners();
  }

  void setVoteOptions(List<String> options) {
    _voteState = _voteState.copyWith(options: options);
    notifyListeners();
  }

  // Reset all state
  void reset() {
    _mainTabIndex = 0;
    _selectedModeIndex = 3;
    _isMicExpanded = false;
    _isTorchOn = false;
    _isCaptured = false;
    _selectedTemplateCategory = 0;
    _isRecording = false;
    _recordingDuration = Duration.zero;
    _overlayTexts.clear();
    _editingOverlayId = null;
    _isDraggingOverlay = false;
    _isNearDelete = false;
    _selectedEffect = null;
    _useDeepARCamera = false;
    _isArModeActive = false;
    _selectedArObject = null;
    _isLiveWithAudio = false;
    _isLiveWithVideo = false;
    _useRestream = false;
    _useAntMedia = false;
    _isStartingLive = false;
    _selectedFriends.clear();
    _selectedSong = null;
    _postMode = SocialPostMode.normal;
    _voteState = const VoteState();
    notifyListeners();
  }

  void setAboutMeEnabled(bool value) {
    _aboutMeEnabled = value;
    notifyListeners();
  }

  void setRankingEnabled(bool value) {
    _rankingEnabled = value;
    notifyListeners();
  }

  void setAllowComments(bool value) {
    _allowComments = value;
    notifyListeners();
  }

  void setFilterCommentsEnabled(bool value) {
    _filterCommentsEnabled = value;
    notifyListeners();
  }

  void setFilterPotentiallyUnkind(bool value) {
    _filterPotentiallyUnkind = value;
    notifyListeners();
  }

  void setFilterCommunityFlagged(bool value) {
    _filterCommunityFlagged = value;
    notifyListeners();
  }

  void setMuteDuration(String value) {
    _muteDuration = value;
    notifyListeners();
  }

  void addBlockedKeyword(String keyword) {
    final text = keyword.trim();

    if (text.isEmpty) return;

    if (!_blockedKeywords.contains(text)) {
      _blockedKeywords.add(text);
      notifyListeners();
    }
  }

  void removeBlockedKeyword(String keyword) {
    _blockedKeywords.remove(keyword);
    notifyListeners();
  }

  Future<bool> updateLiveSettings({
    required BuildContext context,
    required String liveId,
  }) async {
    debugPrint("");
    debugPrint("=========== BUILD LIVE SETTINGS REQUEST ===========");

    final request = LiveCommentSettingsRequestModel(
      allowComments: allowComments,

      filterComment: FilterCommentRequest(
        filterUnkind: filterPotentiallyUnkind,
        filterCommunityFlagged: filterCommunityFlagged,
      ),

      muteDuration: muteDuration,

      blockedKeywords: List<String>.from(blockedKeywords),

      about: AboutRequest(
        description: aboutMeController.text.trim(),
        showIntro: aboutMeEnabled,
      ),

      allowLiveGift: liveGiftsEnabled,

      ranking: rankingEnabled,

      privacy: livePrivacy.wireValue,
    );

    debugPrint(request.toJson().toString());

    final liveProvider = Provider.of<SocialMediaLiveProvider>(
      context,
      listen: false,
    );

    final result = await liveProvider.updateLiveCommentSettings(
      liveId: liveId,
      request: request,
    );

    debugPrint("=========== UPDATE RESULT ===========");
    debugPrint(result.toString());
    debugPrint("====================================");

    return result;
  }

  @override
  void dispose() {
    _liveTitleController.dispose();
    _titleController.dispose();
    _aboutMeController.dispose();
    super.dispose();
  }
}
