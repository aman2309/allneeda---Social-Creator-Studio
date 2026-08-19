import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/update_pin_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/profile_grid_refresh_notifier.dart';
import '../../../../core/utils/token_storage.dart';
import '../../data/models/create_reel_request_model.dart';
import '../../data/models/reel_response_model.dart';
import '../../domain/entities/reel.dart';
import '../../domain/repositories/social_reel_repository.dart';
import '../../domain/usecases/create_reel.dart';
import '../../domain/usecases/get_all_reels.dart';
import '../../domain/usecases/get_reel_by_id.dart';
import '../../domain/usecases/get_reels_by_auth.dart';
import '../../domain/usecases/record_reel_view.dart';
import '../../data/models/reel_model.dart';
import '../../data/models/search_home_data_response_model.dart';
import '../../domain/entities/optimistic_reel_data.dart';
import '../../../business_tag/data/business_tag_lookup.dart';
import '../utils/optimistic_reel_builder.dart';
import '../utils/reel_allow_comments_lookup.dart';

/// Provider for social reels
class SocialReelProvider extends ChangeNotifier {
  SocialReelProvider(
    this._getAllReels,
    this._getReelsByAuth,
    this._repository,
    this._createReel,
    this._getReelById,
    this._recordReelView,
    this._updatePinStatus, // 👈 YE ADD KARNA HAI
  ) {
    _initFromCache();
  }

  Future<void> _initFromCache() async {
    await _loadReelCaptionsTranslationEnabled();
    await _loadFollowedCreatorIds();
    await ReelAllowCommentsLookup.instance.ensureLoaded();
    await _loadCachedReels();
  }

  final GetAllReels _getAllReels;
  final GetReelsByAuth _getReelsByAuth;
  final SocialReelRepository _repository;
  final CreateReel _createReel;
  final GetReelById _getReelById;
  final RecordReelView _recordReelView;
  final UpdatePinStatus _updatePinStatus;

  bool _isLoading = false;
  bool _isLoadingMore = false; // Separate flag for pagination loading
  bool _isLoadingExplore = false;
  bool _isLoadingMoreExplore = false;
  Failure? _error;
  List<Reel> _reels = [];
  List<Reel> _exploreReels = [];
  PaginationModel? _pagination;
  PaginationModel? _explorePagination;

  /// Bumped on every call to a `_reels`-writing loader (loadReels/
  /// loadLocalReels/loadGlobalReels/loadReelsByAuth). Lets a call detect,
  /// after its `await`, whether a newer load (tab switch, refresh) has
  /// superseded it so a late/stale response is dropped instead of
  /// corrupting the feed the user is currently looking at.
  int _feedGeneration = 0;

  /// Bumped only on structural changes to `_reels` (replace, append,
  /// insert/remove, reorder) — NOT on in-place engagement field updates
  /// (like/comment/save/vote/follow), which mounted feed cards already
  /// own locally. Lets consumers memoize expensive per-item mapping work
  /// instead of recomputing it on every notifyListeners().
  int _feedContentRevision = 0;
  int get feedContentRevision => _feedContentRevision;

  String _searchKeyword = '';

  String get searchKeyword => _searchKeyword;

  /// Global Picture-in-Picture state for reels.
  Reel? _pictureInPictureReel;

  SearchHomeData? _searchHomeData;
  bool _isLoadingSearch = false;
  Failure? _searchError;
  String selectedFilter = "all"; // ✅ default

  static const String _reelsCacheKey = 'social_reels_cache_v1';
  static const String _followedCreatorIdsKey =
      'social_reels_followed_creator_ids';

  /// Prefix for optimistic (not yet synced) feed items.
  static const String pendingReelIdPrefix = 'pending_';

  final Set<String> _pendingReelIds = {};

  /// When true, reel title/description on the feed are passed through localization.
  static const String _reelCaptionsTranslationKey =
      'social_reel_captions_translation_enabled';

  /// Creator IDs (user IDs) that the current user has followed from the reel screen.
  /// Persisted so follow status survives refresh and app restart.
  Set<String> _locallyFollowedCreatorIds = {};

  /// Tracks which feed was last loaded so we can refresh correctly after mark-not-interested.
  String? _lastLoadMode; // 'reels' | 'local' | 'global'

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isLoadingExplore => _isLoadingExplore;
  bool get isLoadingMoreExplore => _isLoadingMoreExplore;
  Failure? get error => _error;
  List<Reel> get reels => _reels;
  List<Reel> get exploreReels => _exploreReels;
  PaginationModel? get pagination => _pagination;
  PaginationModel? get explorePagination => _explorePagination;

  /// Currently active Picture-in-Picture reel, if any.
  Reel? get pictureInPictureReel => _pictureInPictureReel;
  bool get isPictureInPictureActive => _pictureInPictureReel != null;

  /// Clear display mode: hides all overlays, shows only mobile icon to restore.
  bool _clearDisplayMode = false;
  bool get isClearDisplayMode => _clearDisplayMode;

  void setClearDisplayMode(bool value) {
    if (_clearDisplayMode != value) {
      _clearDisplayMode = value;
      notifyListeners();
    }
  }

  /// Mirrors "Captions and translation" in reel options — when false, title,
  /// caption, hashtags, and business tags are hidden on the home reel feed;
  /// when true, they are shown (localized).
  bool _reelCaptionsTranslationEnabled = true;

  bool get isReelCaptionsTranslationEnabled => _reelCaptionsTranslationEnabled;

  Future<void> setReelCaptionsTranslationEnabled(bool value) async {
    if (_reelCaptionsTranslationEnabled != value) {
      _reelCaptionsTranslationEnabled = value;
      notifyListeners();
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_reelCaptionsTranslationKey, value);
    } catch (e) {
      debugPrint('SocialReelProvider.setReelCaptionsTranslationEnabled: $e');
    }
  }

  Future<void> _loadReelCaptionsTranslationEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getBool(_reelCaptionsTranslationKey);
      if (cached != null && cached != _reelCaptionsTranslationEnabled) {
        _reelCaptionsTranslationEnabled = cached;
        notifyListeners();
      }
    } catch (e) {
      debugPrint(
        'SocialReelProvider._loadReelCaptionsTranslationEnabled error: $e',
      );
    }
  }

  SearchHomeData? get searchResults => _searchHomeData;
  bool get isLoadingSearch => _isLoadingSearch;
  Failure? get searchError => _searchError;

  Future<bool> togglePinReel(int realPostId) async {
    try {
      final result = await _updatePinStatus(
        UpdatePinStatusParams(realPostId: realPostId),
      );

      return result.fold(
        (failure) {
          _error = failure;
          AppSnackbar.showError(failure.message ?? "Failed to update pin");
          notifyListeners();
          return false;
        },
        (isPinned) {
          /// 🔥 LOCAL UPDATE
          final index = _reels.indexWhere(
            (reel) => reel.realPostId == realPostId,
          );

          if (index != -1) {
            final reel = _reels[index];

            if (reel is ReelModel) {
              _reels[index] = ReelModel(
                id: reel.id,
                title: reel.title,
                description: reel.description,
                image: reel.image,
                emoji: reel.emoji,
                videoUrl: reel.videoUrl,
                coverImage: reel.coverImage,
                status: reel.status,
                createdAt: reel.createdAt,
                updatedAt: reel.updatedAt,
                reelType: reel.reelType,
                songs: reel.songs,
                trackId: reel.trackId,
                songImage: reel.songImage,
                caption: reel.caption,
                hashtag: reel.hashtag,
                businessTags: reel.businessTags,
                createdBy: reel.createdBy,
                updatedBy: reel.updatedBy,
                realPostId: reel.realPostId,
                totalRemix: reel.totalRemix,
                totalLike: reel.totalLike,
                totalComment: reel.totalComment,
                totalGifts: reel.totalGifts,
                totalShare: reel.totalShare,
                totalSaves: reel.totalSaves,
                savedUser: reel.savedUser,
                senderName: reel.senderName,
                senderLogo: reel.senderLogo,
                senderBio: reel.senderBio,
                isFollowedByMe: reel.isFollowedByMe,
                challenName: reel.challenName,
                isProductToBuy: reel.isProductToBuy,
                postType: reel.postType,
                reShare: reel.reShare,
                roseCount: reel.roseCount,
                diamondCount: reel.diamondCount,
                likedByMe: reel.likedByMe,
                realPostLikeId: reel.realPostLikeId,
                voteEnabled: reel.voteEnabled,
                voteOptions: reel.voteOptions,
                voteExpiry: reel.voteExpiry,
                voteCount: reel.voteCount,
                votedByMe: reel.votedByMe,
                totalVote: reel.totalVote,

                /// 🔥 MAIN FIELD
                pinVideo: isPinned,
              );
            }
          }

          /// 🔥 PINNED TOP SORT
          _reels.sort((a, b) {
            final aPin = (a as ReelModel).pinVideo == true ? 1 : 0;
            final bPin = (b as ReelModel).pinVideo == true ? 1 : 0;
            return bPin.compareTo(aPin);
          });
          _feedContentRevision++;

          _error = null;
          notifyListeners();

          /// ✅ SUCCESS MESSAGE
          AppSnackbar.showSuccess(
            isPinned ? "Pinned to profile" : "Unpinned from profile",
          );

          return true;
        },
      );
    } catch (e) {
      _error = UnknownFailure(message: e.toString());
      AppSnackbar.showError("Something went wrong");
      notifyListeners();
      return false;
    }
  }

  Future<void> _loadCachedReels() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(_reelsCacheKey);
      if (cachedJson == null || cachedJson.isEmpty) return;

      final List<dynamic> decoded = json.decode(cachedJson) as List<dynamic>;
      final cachedReels = decoded
          .map((e) => ReelModel.fromJson(e as Map<String, dynamic>))
          .toList();

      if (cachedReels.isNotEmpty) {
        _reels = _mergeReelFeedSettings(cachedReels);
        notifyListeners();
        BusinessTagLookup.instance.ensureLoaded().then((_) {
          notifyListeners();
        });
      }
    } catch (e) {
      debugPrint('SocialReelProvider._loadCachedReels error: $e');
    }
  }

  Future<void> _loadFollowedCreatorIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_followedCreatorIdsKey);
      if (list != null && list.isNotEmpty) {
        _locallyFollowedCreatorIds = list.toSet();
      }
    } catch (e) {
      debugPrint('SocialReelProvider._loadFollowedCreatorIds error: $e');
    }
  }

  /// Enable Picture-in-Picture for the reel with the given realPostId.
  /// Returns true if a matching reel was found and PiP was started.
  bool startPictureInPicture({required int realPostId}) {
    try {
      Reel? target;
      // Prefer the main reels list
      try {
        target = _reels.firstWhere((r) => r.realPostId == realPostId);
      } catch (_) {
        target = null;
      }

      // Fallback to single reel (e.g. opened from single post page)
      if (target == null && _singleReel?.realPostId == realPostId) {
        target = _singleReel;
      }

      if (target == null) {
        debugPrint(
          'SocialReelProvider.startPictureInPicture: Reel not found for realPostId=$realPostId',
        );
        return false;
      }

      // Allow PiP for video, image, or slideshow (at least one media type)
      final hasVideo = target.videoUrl.isNotEmpty;
      final hasImage = target.image.isNotEmpty || target.coverImage.isNotEmpty;
      if (!hasVideo && !hasImage) {
        debugPrint(
          'SocialReelProvider.startPictureInPicture: Reel has no video or image for realPostId=$realPostId',
        );
        return false;
      }

      _pictureInPictureReel = target;
      notifyListeners();
      return true;
    } catch (e, stackTrace) {
      debugPrint(
        'SocialReelProvider.startPictureInPicture: Error starting PiP for realPostId=$realPostId - $e',
      );
      debugPrint(
        'SocialReelProvider.startPictureInPicture: StackTrace: $stackTrace',
      );
      return false;
    }
  }

  /// Disable Picture-in-Picture and clear any active reel.
  void stopPictureInPicture() {
    if (_pictureInPictureReel == null) return;
    _pictureInPictureReel = null;
    notifyListeners();
  }

  Future<void> _persistFollowedCreatorIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _followedCreatorIdsKey,
        _locallyFollowedCreatorIds.toList(),
      );
    } catch (e) {
      debugPrint('SocialReelProvider._persistFollowedCreatorIds error: $e');
    }
  }

  /// Merge local follow status into reels from API (API may not return isFollowedByMe).
  List<Reel> _mergeReelFeedSettings(List<Reel> reels) {
    return ReelAllowCommentsLookup.instance.applyToReels(
      _mergeLocalFollowStatus(reels),
    );
  }

  List<Reel> _mergeLocalFollowStatus(List<Reel> reels) {
    if (_locallyFollowedCreatorIds.isEmpty) return reels;
    return reels.map((reel) {
      final creatorId = reel.createdBy?.toString();
      if (creatorId == null ||
          !_locallyFollowedCreatorIds.contains(creatorId) ||
          reel.isFollowedByMe == true) {
        return reel;
      }
      return ReelModel(
        id: reel.id,
        title: reel.title,
        description: reel.description,
        image: reel.image,
        emoji: reel.emoji,
        videoUrl: reel.videoUrl,
        coverImage: reel.coverImage,
        status: reel.status,
        createdAt: reel.createdAt,
        updatedAt: reel.updatedAt,
        reelType: reel.reelType,
        songs: reel.songs,
        trackId: reel.trackId,
        songImage: reel.songImage,
        caption: reel.caption,
        hashtag: reel.hashtag,
        businessTags: reel.businessTags,
        createdBy: reel.createdBy,
        updatedBy: reel.updatedBy,
        realPostId: reel.realPostId,
        totalRemix: reel.totalRemix,
        totalLike: reel.totalLike,
        totalComment: reel.totalComment,
        totalGifts: reel.totalGifts,
        totalShare: reel.totalShare,
        totalSaves: reel.totalSaves,
        savedUser: reel.savedUser,
        senderName: reel.senderName,
        senderLogo: reel.senderLogo,
        senderBio: reel.senderBio,
        isFollowedByMe: true,
        challenName: reel.challenName,
        isProductToBuy: reel.isProductToBuy,
        postType: reel.postType,
        reShare: reel.reShare,
        roseCount: reel.roseCount,
        diamondCount: reel.diamondCount,
        likedByMe: reel.likedByMe,
        realPostLikeId: reel.realPostLikeId,
        voteEnabled: reel.voteEnabled,
        voteOptions: reel.voteOptions,
        voteExpiry: reel.voteExpiry,
        voteCount: reel.voteCount,
        votedByMe: reel.votedByMe,
        totalVote: reel.totalVote,
        myVote: reel.myVote,
        voteSummary: reel.voteSummary,
        contentType: reel.contentType,
        emotionTag: reel.emotionTag,
        isEffectApplied: reel.isEffectApplied,
        effectName: reel.effectName,
        effectImage: reel.effectImage,
        challengeEffectName: reel.challengeEffectName,
        viewCount: reel.viewCount,
      );
    }).toList();
  }

  /// Remove a reel from the feed and cache (e.g. after marking as not interested).
  void _removeReelFromFeed(int realPostId) {
    _reels.removeWhere((r) => r.realPostId == realPostId);
    _feedContentRevision++;
  }

  Future<void> _cacheReels() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Only cache a limited number of reels to keep payload small
      final models = _reels
          .whereType<ReelModel>()
          .where((r) => !isOptimisticReelId(r.id))
          .take(20)
          .toList();
      if (models.isEmpty) return;

      final encoded = json.encode(models.map((reel) => reel.toJson()).toList());
      await prefs.setString(_reelsCacheKey, encoded);
    } catch (e) {
      debugPrint('SocialReelProvider._cacheReels error: $e');
    }
  }

  bool _updateReelEverywhere(
    int realPostId,
    ReelModel Function(ReelModel reel) update,
  ) {
    var hasChanges = false;

    void updateList(List<Reel> list) {
      for (var i = 0; i < list.length; i++) {
        final reel = list[i];
        if (reel.realPostId == realPostId && reel is ReelModel) {
          list[i] = update(reel);
          hasChanges = true;
        }
      }
    }

    updateList(_reels);
    updateList(_exploreReels);

    final single = _singleReel;
    if (single?.realPostId == realPostId && single is ReelModel) {
      _singleReel = update(single);
      hasChanges = true;
    }

    return hasChanges;
  }

  int? _intFromEngagementUpdate(Map<dynamic, dynamic> update, String key) {
    final value = update[key];
    return value is int ? value : null;
  }

  void applyReelEngagementUpdates(Object? result) {
    if (result is! Map) return;

    var hasChanges = false;
    for (final entry in result.entries) {
      final rawPostId = entry.key;
      final rawUpdate = entry.value;
      if (rawPostId is! int || rawUpdate is! Map) continue;

      hasChanges =
          _updateReelEverywhere(
            rawPostId,
            (reel) => reel.copyWith(
              totalLike: _intFromEngagementUpdate(rawUpdate, 'likes'),
              totalComment: _intFromEngagementUpdate(rawUpdate, 'comments'),
              totalSaves: _intFromEngagementUpdate(rawUpdate, 'saves'),
              likedByMe: rawUpdate['isLiked'] is bool
                  ? rawUpdate['isLiked'] as bool
                  : reel.likedByMe,
              realPostLikeId: rawUpdate.containsKey('realPostLikeId')
                  ? rawUpdate['realPostLikeId'] as int?
                  : reel.realPostLikeId,
            ),
          ) ||
          hasChanges;
    }

    if (hasChanges) notifyListeners();
  }

  /// Increment the totalComment count for a specific reel locally.
  /// This is used to keep feed and explore UI in sync after creating a comment.
  void incrementReelCommentCount(int realPostId) {
    final hasChanges = _updateReelEverywhere(
      realPostId,
      (reel) => reel.copyWith(totalComment: (reel.totalComment ?? 0) + 1),
    );

    if (hasChanges) notifyListeners();
  }

  /// Increment the totalShare count for a specific reel locally.
  /// Keeps the home feed share count in sync after Reel_share/create succeeds.
  void incrementReelShareCount(int realPostId, {int by = 1}) {
    final index = _reels.indexWhere((reel) => reel.realPostId == realPostId);
    if (index == -1) return;

    final reel = _reels[index];
    final updatedReel = ReelModel(
      id: reel.id,
      title: reel.title,
      description: reel.description,
      image: reel.image,
      emoji: reel.emoji,
      videoUrl: reel.videoUrl,
      coverImage: reel.coverImage,
      status: reel.status,
      createdAt: reel.createdAt,
      updatedAt: reel.updatedAt,
      reelType: reel.reelType,
      songs: reel.songs,
      trackId: reel.trackId,
      songImage: reel.songImage,
      caption: reel.caption,
      hashtag: reel.hashtag,
      businessTags: reel.businessTags,
      createdBy: reel.createdBy,
      updatedBy: reel.updatedBy,
      realPostId: reel.realPostId,
      totalRemix: reel.totalRemix,
      totalLike: reel.totalLike,
      totalComment: reel.totalComment,
      totalGifts: reel.totalGifts,
      totalShare: (reel.totalShare ?? 0) + by,
      totalSaves: reel.totalSaves,
      savedUser: reel.savedUser,
      senderName: reel.senderName,
      senderLogo: reel.senderLogo,
      senderBio: reel.senderBio,
      isFollowedByMe: reel.isFollowedByMe,
      challenName: reel.challenName,
      isProductToBuy: reel.isProductToBuy,
      postType: reel.postType,
      reShare: reel.reShare,
      roseCount: reel.roseCount,
      diamondCount: reel.diamondCount,
      likedByMe: reel.likedByMe,
      realPostLikeId: reel.realPostLikeId,
      voteEnabled: reel.voteEnabled,
      voteOptions: reel.voteOptions,
      voteExpiry: reel.voteExpiry,
      voteCount: reel.voteCount,
      votedByMe: reel.votedByMe,
      totalVote: reel.totalVote,
    );

    _reels[index] = updatedReel;
    notifyListeners();
  }

  /// Update like status and count for a specific reel locally.
  /// This is used for optimistic updates when liking/unliking posts.
  void updateReelLikeStatus(int realPostId, bool isLiked, {int? likeId}) {
    final hasChanges = _updateReelEverywhere(realPostId, (reel) {
      final currentLikes = reel.totalLike ?? 0;
      final nextLikes = isLiked ? currentLikes + 1 : currentLikes - 1;

      return reel.copyWith(
        totalLike: nextLikes < 0 ? 0 : nextLikes,
        likedByMe: isLiked,
        realPostLikeId: likeId,
      );
    });

    if (hasChanges) notifyListeners();
  }

  /// Whether the current user has followed this creator (from reel/live follow).
  bool isCreatorFollowed(String creatorId) =>
      creatorId.isNotEmpty && _locallyFollowedCreatorIds.contains(creatorId);

  /// Mark a creator as followed (e.g. after following from live viewer).
  /// Also updates all reels in the current list from that creator so the UI
  /// reflects the change immediately when scrolling (no pull-to-refresh needed).
  void updateCreatorFollowed(String creatorId, bool isFollowed) {
    if (creatorId.isEmpty) return;
    if (isFollowed) {
      _locallyFollowedCreatorIds.add(creatorId);
      _persistFollowedCreatorIds();
    } else {
      _locallyFollowedCreatorIds.remove(creatorId);
      _persistFollowedCreatorIds();
    }
    _updateAllReelsFollowStatusForCreator(creatorId, isFollowed);
    notifyListeners();
  }

  /// Update isFollowedByMe for all reels from a given creator in _reels and _exploreReels.
  void _updateAllReelsFollowStatusForCreator(
    String creatorId,
    bool isFollowed,
  ) {
    void updateList(List<Reel> list) {
      for (int i = 0; i < list.length; i++) {
        final reel = list[i];
        final reelCreatorId = reel.createdBy?.toString();
        if (reelCreatorId == creatorId && reel is ReelModel) {
          list[i] = _reelWithFollowStatus(reel, isFollowed);
        }
      }
    }

    updateList(_reels);
    updateList(_exploreReels);
    _cacheReels();
  }

  ReelModel _reelWithFollowStatus(ReelModel reel, bool isFollowed) {
    return ReelModel(
      id: reel.id,
      title: reel.title,
      description: reel.description,
      image: reel.image,
      emoji: reel.emoji,
      videoUrl: reel.videoUrl,
      coverImage: reel.coverImage,
      status: reel.status,
      createdAt: reel.createdAt,
      updatedAt: reel.updatedAt,
      reelType: reel.reelType,
      songs: reel.songs,
      trackId: reel.trackId,
      songImage: reel.songImage,
      caption: reel.caption,
      hashtag: reel.hashtag,
      businessTags: reel.businessTags,
      createdBy: reel.createdBy,
      updatedBy: reel.updatedBy,
      realPostId: reel.realPostId,
      totalRemix: reel.totalRemix,
      totalLike: reel.totalLike,
      totalComment: reel.totalComment,
      totalGifts: reel.totalGifts,
      totalShare: reel.totalShare,
      totalSaves: reel.totalSaves,
      savedUser: reel.savedUser,
      senderName: reel.senderName,
      senderLogo: reel.senderLogo,
      senderBio: reel.senderBio,
      isFollowedByMe: isFollowed,
      challenName: reel.challenName,
      isProductToBuy: reel.isProductToBuy,
      postType: reel.postType,
      reShare: reel.reShare,
      roseCount: reel.roseCount,
      diamondCount: reel.diamondCount,
      likedByMe: reel.likedByMe,
      realPostLikeId: reel.realPostLikeId,
      voteEnabled: reel.voteEnabled,
      voteOptions: reel.voteOptions,
      voteExpiry: reel.voteExpiry,
      voteCount: reel.voteCount,
      votedByMe: reel.votedByMe,
      totalVote: reel.totalVote,
      myVote: reel.myVote,
      voteSummary: reel.voteSummary,
      contentType: reel.contentType,
      emotionTag: reel.emotionTag,
      isEffectApplied: reel.isEffectApplied,
      effectName: reel.effectName,
      effectImage: reel.effectImage,
      challengeEffectName: reel.challengeEffectName,
      textPostContent: reel.textPostContent,
      location: reel.location,
      locationAddress: reel.locationAddress,
      isVisibility: reel.isVisibility,
      policies: reel.policies,
      allowComments: reel.allowComments,
      allowReuseOfContent: reel.allowReuseOfContent,
      contentDisclosureAds: reel.contentDisclosureAds,
      alternativeText: reel.alternativeText,
      aiGeneratedContent: reel.aiGeneratedContent,
      identifySimilarProducts: reel.identifySimilarProducts,
      allowVisualSearch: reel.allowVisualSearch,
      saveToDevice: reel.saveToDevice,
      saveWithWatermark: reel.saveWithWatermark,
      audienceControl: reel.audienceControl,
      viewCount: reel.viewCount,
    );
  }

  /// Update follow status for a specific reel locally.
  /// Call after successful follow so UI stays in sync on refresh.
  void updateReelFollowStatus(int realPostId, bool isFollowed) {
    final index = _reels.indexWhere((reel) => reel.realPostId == realPostId);
    if (index == -1) return;

    final reel = _reels[index];
    if (isFollowed) {
      final creatorId = reel.createdBy?.toString();
      if (creatorId != null) {
        _locallyFollowedCreatorIds.add(creatorId);
        _persistFollowedCreatorIds();
      }
    }
    final updatedReel = ReelModel(
      id: reel.id,
      title: reel.title,
      description: reel.description,
      image: reel.image,
      emoji: reel.emoji,
      videoUrl: reel.videoUrl,
      coverImage: reel.coverImage,
      status: reel.status,
      createdAt: reel.createdAt,
      updatedAt: reel.updatedAt,
      reelType: reel.reelType,
      songs: reel.songs,
      trackId: reel.trackId,
      songImage: reel.songImage,
      caption: reel.caption,
      hashtag: reel.hashtag,
      businessTags: reel.businessTags,
      createdBy: reel.createdBy,
      updatedBy: reel.updatedBy,
      realPostId: reel.realPostId,
      totalRemix: reel.totalRemix,
      totalLike: reel.totalLike,
      totalComment: reel.totalComment,
      totalGifts: reel.totalGifts,
      totalShare: reel.totalShare,
      totalSaves: reel.totalSaves,
      savedUser: reel.savedUser,
      senderName: reel.senderName,
      senderLogo: reel.senderLogo,
      senderBio: reel.senderBio,
      isFollowedByMe: isFollowed,
      challenName: reel.challenName,
      isProductToBuy: reel.isProductToBuy,
      postType: reel.postType,
      reShare: reel.reShare,
      roseCount: reel.roseCount,
      diamondCount: reel.diamondCount,
      likedByMe: reel.likedByMe,
      realPostLikeId: reel.realPostLikeId,
      voteEnabled: reel.voteEnabled,
      voteOptions: reel.voteOptions,
      voteExpiry: reel.voteExpiry,
      voteCount: reel.voteCount,
      votedByMe: reel.votedByMe,
      totalVote: reel.totalVote,
      myVote: reel.myVote,
      voteSummary: reel.voteSummary,
      contentType: reel.contentType,
      emotionTag: reel.emotionTag,
      isEffectApplied: reel.isEffectApplied,
      effectName: reel.effectName,
      effectImage: reel.effectImage,
      challengeEffectName: reel.challengeEffectName,
      textPostContent: reel.textPostContent,
      location: reel.location,
      locationAddress: reel.locationAddress,
      isVisibility: reel.isVisibility,
      policies: reel.policies,
      allowComments: reel.allowComments,
      allowReuseOfContent: reel.allowReuseOfContent,
      contentDisclosureAds: reel.contentDisclosureAds,
      alternativeText: reel.alternativeText,
      aiGeneratedContent: reel.aiGeneratedContent,
      identifySimilarProducts: reel.identifySimilarProducts,
      allowVisualSearch: reel.allowVisualSearch,
      saveToDevice: reel.saveToDevice,
      saveWithWatermark: reel.saveWithWatermark,
      audienceControl: reel.audienceControl,
      viewCount: reel.viewCount,
    );

    _reels[index] = updatedReel;
    notifyListeners();
  }

  /// Increment rose gift count for a specific reel locally.
  /// This is used for optimistic updates when sending rose gifts.
  void incrementReelRoseCount(int realPostId) {
    final index = _reels.indexWhere((reel) => reel.realPostId == realPostId);
    if (index == -1) return;

    final reel = _reels[index];
    final updatedReel = ReelModel(
      id: reel.id,
      title: reel.title,
      description: reel.description,
      image: reel.image,
      emoji: reel.emoji,
      videoUrl: reel.videoUrl,
      coverImage: reel.coverImage,
      status: reel.status,
      createdAt: reel.createdAt,
      updatedAt: reel.updatedAt,
      reelType: reel.reelType,
      songs: reel.songs,
      trackId: reel.trackId,
      songImage: reel.songImage,
      caption: reel.caption,
      hashtag: reel.hashtag,
      businessTags: reel.businessTags,
      createdBy: reel.createdBy,
      updatedBy: reel.updatedBy,
      realPostId: reel.realPostId,
      totalRemix: reel.totalRemix,
      totalLike: reel.totalLike,
      totalComment: reel.totalComment,
      totalGifts: reel.totalGifts,
      totalShare: reel.totalShare,
      senderName: reel.senderName,
      senderLogo: reel.senderLogo,
      senderBio: reel.senderBio,
      isFollowedByMe: reel.isFollowedByMe,
      challenName: reel.challenName,
      isProductToBuy: reel.isProductToBuy,
      postType: reel.postType,
      reShare: reel.reShare,
      roseCount: (reel.roseCount ?? 0) + 1,
      diamondCount: reel.diamondCount,
      likedByMe: reel.likedByMe,
      realPostLikeId: reel.realPostLikeId,
      voteEnabled: reel.voteEnabled,
      voteOptions: reel.voteOptions,
      voteExpiry: reel.voteExpiry,
      voteCount: reel.voteCount,
      votedByMe: reel.votedByMe,
      totalVote: reel.totalVote,
    );

    _reels[index] = updatedReel;
    notifyListeners();
  }

  /// Increment total gift count for a specific reel locally.
  /// Used when sending virtual coin gifts via giveVirtualCoinToReel API.
  void incrementReelGiftCount(int realPostId) {
    final index = _reels.indexWhere((reel) => reel.realPostId == realPostId);
    if (index == -1) return;

    final reel = _reels[index];
    final updatedReel = ReelModel(
      id: reel.id,
      title: reel.title,
      description: reel.description,
      image: reel.image,
      emoji: reel.emoji,
      videoUrl: reel.videoUrl,
      coverImage: reel.coverImage,
      status: reel.status,
      createdAt: reel.createdAt,
      updatedAt: reel.updatedAt,
      reelType: reel.reelType,
      songs: reel.songs,
      trackId: reel.trackId,
      songImage: reel.songImage,
      caption: reel.caption,
      hashtag: reel.hashtag,
      businessTags: reel.businessTags,
      createdBy: reel.createdBy,
      updatedBy: reel.updatedBy,
      realPostId: reel.realPostId,
      totalRemix: reel.totalRemix,
      totalLike: reel.totalLike,
      totalComment: reel.totalComment,
      totalGifts: (reel.totalGifts ?? 0) + 1,
      totalShare: reel.totalShare,
      senderName: reel.senderName,
      senderLogo: reel.senderLogo,
      senderBio: reel.senderBio,
      isFollowedByMe: reel.isFollowedByMe,
      challenName: reel.challenName,
      isProductToBuy: reel.isProductToBuy,
      postType: reel.postType,
      reShare: reel.reShare,
      roseCount: reel.roseCount,
      diamondCount: reel.diamondCount,
      likedByMe: reel.likedByMe,
      realPostLikeId: reel.realPostLikeId,
      voteEnabled: reel.voteEnabled,
      voteOptions: reel.voteOptions,
      voteExpiry: reel.voteExpiry,
      voteCount: reel.voteCount,
      votedByMe: reel.votedByMe,
      totalVote: reel.totalVote,
    );

    _reels[index] = updatedReel;
    notifyListeners();
  }

  /// Increment diamond gift count for a specific reel locally.
  /// This is used for optimistic updates when sending diamond gifts.
  void incrementReelDiamondCount(int realPostId) {
    final index = _reels.indexWhere((reel) => reel.realPostId == realPostId);
    if (index == -1) return;

    final reel = _reels[index];
    final updatedReel = ReelModel(
      id: reel.id,
      title: reel.title,
      description: reel.description,
      image: reel.image,
      emoji: reel.emoji,
      videoUrl: reel.videoUrl,
      coverImage: reel.coverImage,
      status: reel.status,
      createdAt: reel.createdAt,
      updatedAt: reel.updatedAt,
      reelType: reel.reelType,
      songs: reel.songs,
      trackId: reel.trackId,
      songImage: reel.songImage,
      caption: reel.caption,
      hashtag: reel.hashtag,
      businessTags: reel.businessTags,
      createdBy: reel.createdBy,
      updatedBy: reel.updatedBy,
      realPostId: reel.realPostId,
      totalRemix: reel.totalRemix,
      totalLike: reel.totalLike,
      totalComment: reel.totalComment,
      totalGifts: reel.totalGifts,
      totalShare: reel.totalShare,
      senderName: reel.senderName,
      senderLogo: reel.senderLogo,
      senderBio: reel.senderBio,
      isFollowedByMe: reel.isFollowedByMe,
      challenName: reel.challenName,
      isProductToBuy: reel.isProductToBuy,
      postType: reel.postType,
      reShare: reel.reShare,
      roseCount: reel.roseCount,
      diamondCount: (reel.diamondCount ?? 0) + 1,
      likedByMe: reel.likedByMe,
      realPostLikeId: reel.realPostLikeId,
      voteEnabled: reel.voteEnabled,
      voteOptions: reel.voteOptions,
      voteExpiry: reel.voteExpiry,
      voteCount: reel.voteCount,
      votedByMe: reel.votedByMe,
      totalVote: reel.totalVote,
    );

    _reels[index] = updatedReel;
    notifyListeners();
  }

  /// Remove a reel from the local list (used for optimistic deletes)
  void removeReelLocally(String reelId) {
    _reels.removeWhere((reel) => reel.id == reelId);
    _feedContentRevision++;
    notifyListeners();
  }

  static bool isOptimisticReelId(String id) =>
      id.startsWith(pendingReelIdPrefix);

  bool get hasOptimisticReels => _pendingReelIds.isNotEmpty;

  List<Reel> _collectPendingReels() =>
      _reels.where((r) => _pendingReelIds.contains(r.id)).toList();

  List<Reel> _mergeApiReelsPreservingPending(List<Reel> apiReels) {
    final pending = _collectPendingReels();
    if (pending.isEmpty) return apiReels;
    return [...pending, ...apiReels];
  }

  /// Inserts a local preview of the post at the top of the feed immediately.
  String prependOptimisticReel(OptimisticReelData data) {
    final pendingId =
        '$pendingReelIdPrefix${DateTime.now().millisecondsSinceEpoch}';
    final reel = OptimisticReelBuilder.build(pendingId: pendingId, data: data);
    _pendingReelIds.add(pendingId);
    _reels.removeWhere((r) => r.id == pendingId);
    _reels.insert(0, reel);
    _feedContentRevision++;
    notifyListeners();

    // Safety: never leave "Posting..." stuck if background upload hangs or crashes.
    Timer(const Duration(minutes: 2), () {
      if (_pendingReelIds.contains(pendingId)) {
        debugPrint(
          'Removing stale optimistic reel $pendingId after upload timeout',
        );
        removeOptimisticReel(pendingId);
      }
    });

    return pendingId;
  }

  void removeOptimisticReel(String pendingId) {
    _pendingReelIds.remove(pendingId);
    _reels.removeWhere((r) => r.id == pendingId);
    _feedContentRevision++;
    notifyListeners();
  }

  bool _feedContainsRecentPostFromUser(int? userId) {
    final cutoff = DateTime.now().subtract(const Duration(minutes: 10));
    return _reels.any(
      (r) =>
          !isOptimisticReelId(r.id) &&
          r.createdAt.isAfter(cutoff) &&
          (userId == null || r.createdBy == userId),
    );
  }

  Future<void> _reloadCurrentFeedPageOne() async {
    if (_lastLoadMode == 'local') {
      await loadLocalReels(page: 1, limit: 10);
    } else if (_lastLoadMode == 'global') {
      await loadGlobalReels(page: 1, limit: 10);
    } else {
      await loadReels(page: 1, limit: 10);
    }
  }

  /// Called after background upload + create API succeeds.
  Future<void> syncFeedAfterPostCreated({String? pendingReelId}) async {
    final userIdStr = await TokenStorage.getUserId();
    final createdBy = int.tryParse(userIdStr ?? '');

    final pendingAllowComments = _readPendingAllowComments(pendingReelId);

    // Clear "Posting..." immediately — do not wait for feed reload (can hang).
    if (pendingReelId != null && _pendingReelIds.contains(pendingReelId)) {
      removeOptimisticReel(pendingReelId);
    }

    try {
      await _reloadCurrentFeedPageOne().timeout(
        const Duration(seconds: 25),
        onTimeout: () {
          debugPrint('syncFeedAfterPostCreated: feed reload timed out');
        },
      );
    } catch (e) {
      debugPrint('syncFeedAfterPostCreated: feed reload failed: $e');
    }

    if (pendingAllowComments == false) {
      await _markCommentsDisabledOnRecentPost(createdBy);
    }

    if (!_feedContainsRecentPostFromUser(createdBy)) {
      for (var attempt = 0; attempt < 2; attempt++) {
        await Future.delayed(const Duration(milliseconds: 1200));
        try {
          await _reloadCurrentFeedPageOne().timeout(
            const Duration(seconds: 20),
          );
        } catch (_) {}
        if (_feedContainsRecentPostFromUser(createdBy)) break;
      }
    }

    ProfileGridRefreshNotifier.instance.requestRefresh();
  }

  bool? _readPendingAllowComments(String? pendingReelId) {
    if (pendingReelId == null) return null;
    for (final reel in _reels) {
      if (reel.id == pendingReelId) return reel.allowComments;
    }
    return null;
  }

  Future<void> _markCommentsDisabledOnRecentPost(int? userId) async {
    final cutoff = DateTime.now().subtract(const Duration(minutes: 15));
    final candidates = _reels.where(
      (r) =>
          !isOptimisticReelId(r.id) &&
          r.createdAt.isAfter(cutoff) &&
          (userId == null || r.createdBy == userId),
    );
    if (candidates.isEmpty) return;

    final target = candidates.reduce(
      (a, b) => a.createdAt.isAfter(b.createdAt) ? a : b,
    );
    final postId = target.realPostId;
    if (postId == null) return;

    await ReelAllowCommentsLookup.instance.disable(postId);

    final index = _reels.indexWhere((r) => r.id == target.id);
    if (index == -1) return;

    final reel = _reels[index];
    if (reel is ReelModel) {
      _reels[index] = reel.copyWithAllowComments(false);
      notifyListeners();
    }
  }

  /// Called when background upload/create fails or is cancelled.
  void onPostUploadFailed(String pendingReelId) {
    removeOptimisticReel(pendingReelId);
  }

  // Future<void> loadReels({
  //   int page = 1,
  //   int limit = 10,
  //   String search = '',
  //   bool status = true,
  //   String sortBy = 'created_at',
  //   String sortOrder = 'desc',
  // }) async {
  //   debugPrint("######## LOAD REELS CALLED ########");
  //
  //   // If loading page 1, replace the list. Otherwise, append to it.
  //   final isFirstPage = page == 1;
  //
  //   // Use _isLoading for first page, _isLoadingMore for subsequent pages
  //   if (isFirstPage) {
  //     _isLoading = true;
  //   } else {
  //     _isLoadingMore = true;
  //   }
  //   _error = null;
  //   notifyListeners();
  //
  //   await BusinessTagLookup.instance.ensureLoaded();
  //
  //   final params = GetAllReelsParams(
  //     page: page,
  //     limit: limit,
  //     search: search,
  //     status: status,
  //     sortBy: sortBy,
  //     sortOrder: sortOrder,
  //   );
  //
  //   final result = await _getAllReels(params);
  //
  //   await result.fold(
  //     (failure) {
  //       _error = failure;
  //       if (isFirstPage) {
  //         _isLoading = false;
  //       } else {
  //         _isLoadingMore = false;
  //       }
  //     },
  //
  //     // (response) async {
  //     //   await BusinessTagLookup.instance.ensureLoaded();
  //     //   final merged = _mergeReelFeedSettings(response.data);
  //     //   if (isFirstPage) {
  //     //     debugPrint("API Response Count = ${response.data.length}");
  //     //     _reels = _mergeApiReelsPreservingPending(merged);
  //     //     _isLoading = false;
  //     //     await ReelAllowCommentsLookup.instance.syncPersistedDisabledIds();
  //     //     await _cacheReels();
  //     //   } else {
  //     //     // Append new items for pagination
  //     //     _reels.addAll(merged);
  //     //     _isLoadingMore = false;
  //     //   }
  //     //   _pagination = response.pagination;
  //     // },
  //         (response) async {
  //       await BusinessTagLookup.instance.ensureLoaded();
  //
  //       debugPrint("API Response Count = ${response.data.length}");
  //
  //       final merged = _mergeReelFeedSettings(response.data);
  //       debugPrint("After merge = ${merged.length}");
  //
  //       final finalList = _mergeApiReelsPreservingPending(merged);
  //       debugPrint("After pending merge = ${finalList.length}");
  //
  //       if (isFirstPage) {
  //         _reels = finalList;
  //         debugPrint("Assigned reels = ${_reels.length}");
  //
  //         _isLoading = false;
  //         await ReelAllowCommentsLookup.instance.syncPersistedDisabledIds();
  //         await _cacheReels();
  //       } else {
  //         _reels.addAll(merged);
  //         debugPrint("Pagination reels = ${_reels.length}");
  //
  //         _isLoadingMore = false;
  //       }
  //
  //       _pagination = response.pagination;
  //     },
  //   );
  //
  //   _lastLoadMode = 'reels';
  //   notifyListeners();
  // }
  //

  Future<bool> loadReels({
    int page = 1,
    int limit = 10,
    String search = '',
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    debugPrint("========== LOAD REELS START ==========");
    debugPrint("Provider Hash : ${identityHashCode(this)}");
    debugPrint("Current Reels : ${_reels.length}");

    final requestGen = ++_feedGeneration;
    final isFirstPage = page == 1;

    if (isFirstPage) {
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }
    _error = null;
    notifyListeners();

    await BusinessTagLookup.instance.ensureLoaded();

    final params = GetAllReelsParams(
      page: page,
      limit: limit,
      search: search,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );

    final result = await _getAllReels(params);

    if (requestGen != _feedGeneration) {
      // A newer load (tab switch/refresh) superseded this one; drop it.
      debugPrint("LOAD REELS DISCARDED (stale generation)");
      return false;
    }

    var success = false;

    await result.fold(
      (failure) async {
        debugPrint("LOAD REELS FAILED");
        debugPrint(failure.message);

        _error = failure;
        if (isFirstPage) {
          _isLoading = false;
        } else {
          _isLoadingMore = false;
        }
      },
      (response) async {
        debugPrint("API Response Count = ${response.data.length}");

        if (response.data.isNotEmpty) {
          final first = response.data.first;

          debugPrint(
            "FIRST ITEM => "
            "id=${first.realPostId} "
            "title=${first.title} "
            "postType=${first.postType} "
            "reelType=${first.reelType}",
          );
        }

        await BusinessTagLookup.instance.ensureLoaded();
        final merged = _mergeReelFeedSettings(response.data);

        debugPrint("After merge = ${merged.length}");

        final finalList = _mergeApiReelsPreservingPending(merged);

        debugPrint("After pending merge = ${finalList.length}");

        if (isFirstPage) {
          _reels = List<Reel>.from(finalList);

          debugPrint("Assigned reels = ${_reels.length}");

          for (final e in _reels) {
            debugPrint(
              "LOCAL => "
              "id=${e.realPostId} "
              "title=${e.title} "
              "postType=${e.postType} "
              "reelType=${e.reelType}",
            );
          }

          _isLoading = false;

          await ReelAllowCommentsLookup.instance.syncPersistedDisabledIds();

          await _cacheReels();
        } else {
          final existingIds = _reels.map((r) => r.id).toSet();
          final newItems = merged
              .where((r) => !existingIds.contains(r.id))
              .toList();
          _reels.addAll(newItems);

          debugPrint("Pagination reels = ${_reels.length}");

          _isLoadingMore = false;
        }

        _pagination = response.pagination;
        _feedContentRevision++;
        success = true;

        debugPrint("FINAL PROVIDER REELS = ${_reels.length}");
      },
    );

    _lastLoadMode = 'reels';

    debugPrint("========== LOAD REELS END ==========");

    notifyListeners();
    return success;
  }

  Future<bool> loadReelsByAuth({
    int page = 1,
    int limit = 20,
    bool status = true,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    final requestGen = ++_feedGeneration;
    _isLoading = true;
    _error = null;
    notifyListeners();

    final params = GetReelsByAuthParams(
      page: page,
      limit: limit,
      status: status,
      sortBy: sortBy,
      sortOrder: sortOrder,
    );

    final result = await _getReelsByAuth(params);

    if (requestGen != _feedGeneration) return false;

    var success = false;
    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (response) {
        _reels = _mergeReelFeedSettings(response.data);
        _pagination = response.pagination;
        _isLoading = false;
        _feedContentRevision++;
        success = true;
      },
    );

    notifyListeners();
    return success;
  }

  Future<bool> loadLocalReels({int page = 1, int limit = 10}) async {
    final requestGen = ++_feedGeneration;
    final isFirstPage = page == 1;

    if (isFirstPage) {
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }
    _error = null;
    notifyListeners();

    final result = await _repository.getLocalReelsByAuth(
      page: page,
      limit: limit,
    );

    if (requestGen != _feedGeneration) return false;

    var success = false;

    await result.fold(
      (failure) {
        _error = failure;
        if (isFirstPage) {
          _isLoading = false;
        } else {
          _isLoadingMore = false;
        }
      },
      (response) async {
        final merged = _mergeReelFeedSettings(response.data);
        if (isFirstPage) {
          _reels = _mergeApiReelsPreservingPending(merged);
          _isLoading = false;
          await ReelAllowCommentsLookup.instance.syncPersistedDisabledIds();
          await _cacheReels();
        } else {
          final existingIds = _reels.map((r) => r.id).toSet();
          final newItems = merged
              .where((r) => !existingIds.contains(r.id))
              .toList();
          _reels.addAll(newItems);
          _isLoadingMore = false;
        }
        _pagination = response.pagination;
        _feedContentRevision++;
        success = true;
      },
    );

    _lastLoadMode = 'local';
    notifyListeners();
    return success;
  }

  Future<bool> loadGlobalReels({int page = 1, int limit = 10}) async {
    // If loading page 1, replace the list. Otherwise, append to it.
    final requestGen = ++_feedGeneration;
    final isFirstPage = page == 1;

    // Use _isLoading for first page, _isLoadingMore for subsequent pages
    if (isFirstPage) {
      _isLoading = true;
    } else {
      _isLoadingMore = true;
    }
    _error = null;
    notifyListeners();

    final result = await _repository.getGlobalReelsByAuth(
      page: page,
      limit: limit,
    );

    if (requestGen != _feedGeneration) return false;

    var success = false;

    await result.fold(
      (failure) {
        _error = failure;
        if (isFirstPage) {
          _isLoading = false;
        } else {
          _isLoadingMore = false;
        }
      },
      (response) async {
        final merged = _mergeReelFeedSettings(response.data);
        if (isFirstPage) {
          _reels = _mergeApiReelsPreservingPending(merged);
          _isLoading = false;
          await ReelAllowCommentsLookup.instance.syncPersistedDisabledIds();
          await _cacheReels();
        } else {
          // Append new items for pagination, skipping duplicates
          final existingIds = _reels.map((r) => r.id).toSet();
          final newItems = merged
              .where((r) => !existingIds.contains(r.id))
              .toList();
          _reels.addAll(newItems);
          _isLoadingMore = false;
        }
        _pagination = response.pagination;
        _feedContentRevision++;
        success = true;
      },
    );

    _lastLoadMode = 'global';
    notifyListeners();
    return success;
  }

  // Future<void> loadExploreReels({int page = 1, int limit = 10}) async {
  //   // If loading page 1, replace the list. Otherwise, append to it.
  //   final isFirstPage = page == 1;
  //
  //   // Use _isLoadingExplore for first page, _isLoadingMore for subsequent pages
  //   if (isFirstPage) {
  //     _isLoadingExplore = true;
  //   } else {
  //     _isLoadingMore = true;
  //   }
  //   _error = null;
  //   notifyListeners();
  //
  //   final result = await _repository.getAllExploreReels(
  //     page: page,
  //     limit: limit,
  //   );
  //
  //   await result.fold(
  //     (failure) {
  //       _error = failure;
  //       if (isFirstPage) {
  //         _isLoadingExplore = false;
  //       } else {
  //         _isLoadingMore = false;
  //       }
  //     },
  //     (response) async {
  //       final merged = _mergeLocalFollowStatus(response.data);
  //       if (isFirstPage) {
  //         _exploreReels = merged;
  //         _isLoadingExplore = false;
  //         // We only cache the main reels feed, not explore reels
  //       } else {
  //         // Append new items for pagination
  //         _exploreReels.addAll(merged);
  //         _isLoadingMore = false;
  //       }
  //       _explorePagination = response.pagination;
  //     },
  //   );
  //
  //   notifyListeners();
  // }

  // Future<void> loadExploreReels({
  //   int page = 1,
  //   int limit = 20,
  //   bool isRefresh = false,
  // }) async {
  //   final isFirstPage = page == 1;
  //
  //   if (_isLoadingExplore || _isLoadingMore) return;
  //
  //   // ✅ Stop if no more pages
  //   if (!isFirstPage &&
  //       _explorePagination != null &&
  //       (_explorePagination!.currentPage ?? 1) >=
  //           (_explorePagination!.totalPages ?? 1)) {
  //     return;
  //   }
  //
  //   if (isRefresh) {
  //     page = 1;
  //     _exploreReels.clear();
  //     _explorePagination = null;
  //   }
  //
  //   if (isFirstPage) {
  //     _isLoadingExplore = true;
  //   } else {
  //     _isLoadingMore = true;
  //   }
  //
  //   _error = null;
  //   notifyListeners();
  //
  //   final result = await _repository.getAllExploreReels(
  //     page: page,
  //     limit: limit,
  //   );
  //
  //   result.fold(
  //         (failure) {
  //       _error = failure;
  //     },
  //         (response) {
  //       final merged = _mergeLocalFollowStatus(response.data);
  //
  //       if (isFirstPage) {
  //         _exploreReels = merged;
  //       } else {
  //         final existingIds = _exploreReels.map((e) => e.id).toSet();
  //
  //         final newItems =
  //         merged.where((e) => !existingIds.contains(e.id)).toList();
  //
  //         _exploreReels.addAll(newItems);
  //       }
  //
  //       _explorePagination = response.pagination;
  //     },
  //   );
  //
  //   _isLoadingExplore = false;
  //   _isLoadingMore = false;
  //
  //   notifyListeners();
  // }

  Future<void> loadExploreReels({
    int page = 1,
    int limit = 20,
    bool isRefresh = false,
    String? search, // ✅ ADD THIS
  }) async {
    final isFirstPage = page == 1;

    if (_isLoadingExplore || _isLoadingMoreExplore) return;

    /// ✅ update search keyword
    if (search != null) {
      _searchKeyword = search;
    }

    /// ✅ Stop if no more pages
    if (!isFirstPage &&
        _explorePagination != null &&
        _explorePagination!.currentPage >= _explorePagination!.totalPages) {
      return;
    }

    if (isRefresh || isFirstPage) {
      page = 1;
      _exploreReels.clear();
      _explorePagination = null;
    }

    if (isFirstPage) {
      _isLoadingExplore = true;
    } else {
      _isLoadingMoreExplore = true;
    }

    _error = null;
    notifyListeners();

    final result = await _repository.getAllExploreReels(
      page: page,
      limit: limit,
      search: _searchKeyword, // ✅ PASS HERE
    );

    result.fold(
      (failure) {
        _error = failure;
      },
      (response) {
        final merged = _mergeReelFeedSettings(response.data);

        if (isFirstPage) {
          _exploreReels = merged;
        } else {
          final existingIds = _exploreReels.map((e) => e.id).toSet();

          final newItems = merged
              .where((e) => !existingIds.contains(e.id))
              .toList();

          _exploreReels.addAll(newItems);
        }

        _explorePagination = response.pagination;
      },
    );

    _isLoadingExplore = false;
    _isLoadingMoreExplore = false;

    notifyListeners();
  }

  // Future<void> loadSearchHomeData(String search) async {
  //   if (search.trim().isEmpty) {
  //     _searchHomeData = null;
  //     _searchError = null;
  //     notifyListeners();
  //     return;
  //   }
  //
  //   _isLoadingSearch = true;
  //   _searchError = null;
  //   _searchHomeData = null;
  //   notifyListeners();
  //
  //   final result = await _repository.searchHomeData(search.trim());
  //
  //   result.fold(
  //     (failure) {
  //       _searchError = failure;
  //       _searchHomeData = null;
  //       _isLoadingSearch = false;
  //     },
  //     (response) {
  //       _searchHomeData = response.data;
  //       _searchError = null;
  //       _isLoadingSearch = false;
  //     },
  //   );
  //
  //   notifyListeners();
  // }

  // Future<void> loadSearchHomeData(String search) async {
  //   _isLoadingSearch = true;
  //   _searchError = null;
  //   notifyListeners();
  //
  //   final result = await _repository.searchHomeData(search.trim());
  //
  //   result.fold(
  //         (failure) {
  //       _searchError = failure;
  //       _searchHomeData = null;
  //       _isLoadingSearch = false;
  //     },
  //         (response) {
  //       _searchHomeData = response.data;
  //       _searchError = null;
  //       _isLoadingSearch = false;
  //     },
  //   );
  //
  //   notifyListeners();
  // }
  Future<void> loadSearchHomeData(
    String search, {
    String filter = "all", // ✅ default safe
  }) async {
    _isLoadingSearch = true;
    _searchError = null;
    selectedFilter = filter; // ✅ ADD THIS LINE

    notifyListeners();

    final result = await _repository.searchHomeData(
      search.trim(),
      filter: filter, // ✅ MAIN FIX
    );

    result.fold(
      (failure) {
        _searchError = failure;
        _searchHomeData = null;
        _isLoadingSearch = false;
      },
      (response) {
        _searchHomeData = response.data;
        _searchError = null;
        _isLoadingSearch = false;
      },
    );

    notifyListeners();
  }

  void clearSearchResults() {
    _searchHomeData = null;
    _searchError = null;
    notifyListeners();
  }

  Reel? _singleReel;
  bool _isLoadingSingleReel = false;
  Failure? _singleReelError;

  Reel? get singleReel => _singleReel;
  bool get isLoadingSingleReel => _isLoadingSingleReel;
  Failure? get singleReelError => _singleReelError;

  Future<void> loadReelById(int realPostId) async {
    _isLoadingSingleReel = true;
    _singleReelError = null;
    _singleReel = null;

    // Defer notification to avoid "setState() or markNeedsBuild() called during build" errors
    // when called from initState or build methods.
    scheduleMicrotask(() => notifyListeners());

    final result = await _getReelById(realPostId);

    result.fold(
      (failure) {
        _singleReelError = failure;
        _isLoadingSingleReel = false;
      },
      (response) {
        _singleReel = response.data;
        _isLoadingSingleReel = false;
      },
    );

    notifyListeners();
  }

  Future<bool> recordReelView(int realPostId) async {
    final result = await _recordReelView(
      RecordReelViewParams(realPostId: realPostId),
    );

    return result.fold(
      (failure) {
        debugPrint(
          'SocialReelProvider.recordReelView failed: ${failure.message}',
        );
        return false;
      },
      (serverViewCount) {
        final nextViewCount =
            serverViewCount ?? ((_currentViewCount(realPostId) ?? 0) + 1);
        _updateReelViewCount(realPostId, nextViewCount);
        notifyListeners();
        return true;
      },
    );
  }

  int? _currentViewCount(int realPostId) {
    final counts = <int>[];

    void collectFrom(List<Reel> list) {
      for (final reel in list) {
        if (reel.realPostId == realPostId && reel.viewCount != null) {
          counts.add(reel.viewCount!);
        }
      }
    }

    collectFrom(_reels);
    collectFrom(_exploreReels);
    if (_singleReel?.realPostId == realPostId &&
        _singleReel?.viewCount != null) {
      counts.add(_singleReel!.viewCount!);
    }

    if (counts.isEmpty) return null;
    return counts.reduce((a, b) => a > b ? a : b);
  }

  void _updateReelViewCount(int realPostId, int viewCount) {
    void updateList(List<Reel> list) {
      for (var i = 0; i < list.length; i++) {
        final reel = list[i];
        if (reel.realPostId == realPostId && reel is ReelModel) {
          list[i] = reel.copyWith(viewCount: viewCount);
        }
      }
    }

    updateList(_reels);
    updateList(_exploreReels);

    final single = _singleReel;
    if (single?.realPostId == realPostId && single is ReelModel) {
      _singleReel = single.copyWith(viewCount: viewCount);
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear all reel data and cache. Call on logout so next user gets fresh data.
  void clearCacheOnLogout() {
    _reels = [];
    _exploreReels = [];
    _pagination = null;
    _explorePagination = null;
    _locallyFollowedCreatorIds = {};
    _searchHomeData = null;
    _singleReel = null;
    _singleReelError = null;
    _error = null;
    _lastLoadMode = null;
    _pictureInPictureReel = null;
    _feedContentRevision++;
    notifyListeners();
  }

  Future<int?> likeReel({required int realPostId, required bool status}) async {
    try {
      debugPrint(
        'SocialReelProvider.likeReel: Starting with realPostId: $realPostId, status: $status',
      );

      // Get numeric user ID from JWT token
      int? likeBy;

      // First, try to get from JWT token
      final token = await TokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        try {
          // Decode JWT token to get user_id
          final parts = token.split('.');
          if (parts.length == 3) {
            // Decode the payload (second part)
            final payload = parts[1];
            // Add padding if needed
            String normalizedPayload = payload;
            switch (payload.length % 4) {
              case 1:
                normalizedPayload += '===';
                break;
              case 2:
                normalizedPayload += '==';
                break;
              case 3:
                normalizedPayload += '=';
                break;
            }

            // Decode base64
            final base64Decoded = base64.decode(normalizedPayload);
            final decodedString = utf8.decode(base64Decoded);
            final payloadJson =
                json.decode(decodedString) as Map<String, dynamic>;

            // Extract user_id from token payload
            final userIdFromToken = payloadJson['user_id'] as int?;
            if (userIdFromToken != null) {
              likeBy = userIdFromToken;
              debugPrint(
                'SocialReelProvider.likeReel: Got user_id from JWT token: $likeBy',
              );
            }
          }
        } catch (e) {
          debugPrint(
            'SocialReelProvider.likeReel: Error decoding JWT token: $e',
          );
        }
      }

      // Fallback: try to parse stored user ID as integer
      if (likeBy == null) {
        final userIdString = await TokenStorage.getUserId();
        debugPrint(
          'SocialReelProvider.likeReel: userIdString from storage: $userIdString',
        );

        if (userIdString != null && userIdString.isNotEmpty) {
          likeBy = int.tryParse(userIdString);
        }
      }

      if (likeBy == null) {
        debugPrint(
          'SocialReelProvider.likeReel: Could not get numeric user ID',
        );
        const errorMessage = 'User ID not found. Please login again.';
        _error = const ServerFailure(message: errorMessage, statusCode: 401);
        // Show error in snackbar
        AppSnackbar.showError(errorMessage);
        notifyListeners();
        return null;
      }

      debugPrint(
        'SocialReelProvider.likeReel: Calling repository with realPostId: $realPostId, likeBy: $likeBy, status: $status',
      );
      final result = await _repository.likeReel(
        realPostId: realPostId,
        likeBy: likeBy,
        status: status,
      );

      return result.fold(
        (failure) {
          debugPrint(
            'SocialReelProvider.likeReel: Repository returned failure: ${failure.message}',
          );
          _error = failure;
          // Show error in snackbar (API errors are already shown by error interceptor,
          // but we show it here too in case the error interceptor didn't catch it)
          final errorMessage = failure.message ?? 'An error occurred';
          AppSnackbar.showError(errorMessage);
          notifyListeners();
          return null;
        },
        (realPostLikeId) {
          debugPrint(
            'SocialReelProvider.likeReel: Repository returned success with Real_Post_Like_id: $realPostLikeId',
          );
          _error = null;
          notifyListeners();
          return realPostLikeId;
        },
      );
    } catch (e, stackTrace) {
      debugPrint('SocialReelProvider.likeReel: Exception caught: $e');
      debugPrint('SocialReelProvider.likeReel: StackTrace: $stackTrace');
      final errorMessage = e.toString();
      _error = UnknownFailure(message: errorMessage);
      // Show error in snackbar
      AppSnackbar.showError(errorMessage);
      notifyListeners();
      return null;
    }
  }

  Future<bool> unlikeReel({required int realPostId}) async {
    try {
      debugPrint(
        'SocialReelProvider.unlikeReel: Starting with realPostId: $realPostId',
      );

      final result = await _repository.deleteLike(realPostId);

      return result.fold(
        (failure) {
          debugPrint(
            'SocialReelProvider.unlikeReel: Repository returned failure: ${failure.message}',
          );
          _error = failure;
          // Show error in snackbar (API errors are already shown by error interceptor,
          // but we show it here too in case the error interceptor didn't catch it)
          final errorMessage = failure.message ?? 'An error occurred';
          AppSnackbar.showError(errorMessage);
          notifyListeners();
          return false;
        },
        (_) {
          debugPrint(
            'SocialReelProvider.unlikeReel: Repository returned success',
          );
          _error = null;
          notifyListeners();
          return true;
        },
      );
    } catch (e, stackTrace) {
      debugPrint('SocialReelProvider.unlikeReel: Exception caught: $e');
      debugPrint('SocialReelProvider.unlikeReel: StackTrace: $stackTrace');
      final errorMessage = e.toString();
      _error = UnknownFailure(message: errorMessage);
      // Show error in snackbar
      AppSnackbar.showError(errorMessage);
      notifyListeners();
      return false;
    }
  }

  final Set<int> _notInterestedPostIds = {};

  bool isNotInterested(int postId) {
    return _notInterestedPostIds.contains(postId);
  }

  void toggleNotInterestedLocal(int postId) {
    if (_notInterestedPostIds.contains(postId)) {
      _notInterestedPostIds.remove(postId);
    } else {
      _notInterestedPostIds.add(postId);
    }
    notifyListeners();
  }

  Future<bool> markNotInterestedPost({required int realPostId}) async {
    try {
      debugPrint(
        'SocialReelProvider.markNotInterestedPost: Starting with realPostId: $realPostId',
      );

      final result = await _repository.markNotInterestedPost(realPostId);

      return await result.fold(
        (failure) {
          debugPrint(
            'SocialReelProvider.markNotInterestedPost: Repository returned failure: ${failure.message}',
          );
          _error = failure;
          final errorMessage = failure.message ?? 'An error occurred';
          AppSnackbar.showError(errorMessage);
          notifyListeners();
          return false;
        },
        (_) async {
          debugPrint(
            'SocialReelProvider.markNotInterestedPost: Repository returned success',
          );
          _error = null;
          AppSnackbar.showSuccess('Post marked as not interested');
          notifyListeners();

          // Refresh feed from API so the post is removed server-side
          if (_lastLoadMode == 'reels') {
            await loadReels(page: 1, limit: 10);
          } else if (_lastLoadMode == 'local') {
            await loadLocalReels();
          } else if (_lastLoadMode == 'global') {
            await loadGlobalReels(page: 1, limit: 10);
          } else {
            _removeReelFromFeed(realPostId);
            await _cacheReels();
            notifyListeners();
          }
          return true;
        },
      );
    } catch (e, stackTrace) {
      debugPrint(
        'SocialReelProvider.markNotInterestedPost: Exception caught: $e',
      );
      debugPrint(
        'SocialReelProvider.markNotInterestedPost: StackTrace: $stackTrace',
      );
      final errorMessage = e.toString();
      _error = UnknownFailure(message: errorMessage);
      AppSnackbar.showError(errorMessage);
      notifyListeners();
      return false;
    }
  }

  /// Update save status locally after save/unsave (for optimistic UI sync).
  void updateReelSaveStatus(
    int realPostId,
    bool isSaved, {
    int? currentUserId,
  }) {
    _updateReelSaveStatusInList(_reels, realPostId, isSaved, currentUserId);
    _updateReelSaveStatusInList(
      _exploreReels,
      realPostId,
      isSaved,
      currentUserId,
    );
    notifyListeners();
  }

  void _updateReelSaveStatusInList(
    List<Reel> list,
    int realPostId,
    bool isSaved,
    int? currentUserId,
  ) {
    final index = list.indexWhere((reel) => reel.realPostId == realPostId);
    if (index == -1) return;

    final reel = list[index];
    int newTotalSaves = reel.totalSaves ?? 0;
    newTotalSaves = isSaved
        ? newTotalSaves + 1
        : (newTotalSaves > 0 ? newTotalSaves - 1 : 0);

    List<int>? newSavedUser = reel.savedUser;
    if (currentUserId != null) {
      final savedList = newSavedUser != null
          ? List<int>.from(newSavedUser)
          : <int>[];
      if (isSaved) {
        if (!savedList.contains(currentUserId)) savedList.add(currentUserId);
      } else {
        savedList.remove(currentUserId);
      }
      newSavedUser = savedList.isEmpty ? null : savedList;
    }

    final updatedReel = ReelModel(
      id: reel.id,
      title: reel.title,
      description: reel.description,
      image: reel.image,
      emoji: reel.emoji,
      videoUrl: reel.videoUrl,
      coverImage: reel.coverImage,
      status: reel.status,
      createdAt: reel.createdAt,
      updatedAt: reel.updatedAt,
      reelType: reel.reelType,
      songs: reel.songs,
      trackId: reel.trackId,
      songImage: reel.songImage,
      caption: reel.caption,
      hashtag: reel.hashtag,
      businessTags: reel.businessTags,
      createdBy: reel.createdBy,
      updatedBy: reel.updatedBy,
      realPostId: reel.realPostId,
      totalRemix: reel.totalRemix,
      totalLike: reel.totalLike,
      totalComment: reel.totalComment,
      totalGifts: reel.totalGifts,
      totalShare: reel.totalShare,
      totalSaves: newTotalSaves,
      savedUser: newSavedUser ?? reel.savedUser,
      senderName: reel.senderName,
      senderLogo: reel.senderLogo,
      senderBio: reel.senderBio,
      isFollowedByMe: reel.isFollowedByMe,
      challenName: reel.challenName,
      isProductToBuy: reel.isProductToBuy,
      postType: reel.postType,
      reShare: reel.reShare,
      roseCount: reel.roseCount,
      diamondCount: reel.diamondCount,
      likedByMe: reel.likedByMe,
      realPostLikeId: reel.realPostLikeId,
      voteEnabled: reel.voteEnabled,
      voteOptions: reel.voteOptions,
      voteExpiry: reel.voteExpiry,
      voteCount: reel.voteCount,
      votedByMe: reel.votedByMe,
      totalVote: reel.totalVote,
      myVote: reel.myVote,
      voteSummary: reel.voteSummary,
      contentType: reel.contentType,
      emotionTag: reel.emotionTag,
      isEffectApplied: reel.isEffectApplied,
      effectName: reel.effectName,
      effectImage: reel.effectImage,
      challengeEffectName: reel.challengeEffectName,
      viewCount: reel.viewCount,
    );
    list[index] = updatedReel;
  }

  // Future<bool> saveOrUnsaveUserPost({required int realPostId}) async {
  //   try {
  //     debugPrint(
  //       'SocialReelProvider.saveOrUnsaveUserPost: Starting with realPostId: $realPostId',
  //     );
  //
  //     final result = await _repository.saveOrUnsaveUserPost(realPostId);
  //
  //     return result.fold(
  //       (failure) {
  //         debugPrint(
  //           'SocialReelProvider.saveOrUnsaveUserPost: Repository returned failure: ${failure.message}',
  //         );
  //         _error = failure;
  //         final errorMessage = failure.message ?? 'An error occurred';
  //         AppSnackbar.showError(errorMessage);
  //         notifyListeners();
  //         return false;
  //       },
  //       (_) {
  //         debugPrint(
  //           'SocialReelProvider.saveOrUnsaveUserPost: Repository returned success',
  //         );
  //         _error = null;
  //         AppSnackbar.showSuccess(_.message ?? 'Success');
  //         // AppSnackbar.showSuccess('Post saved successfully');
  //         notifyListeners();
  //         return true;
  //       },
  //     );
  //   } catch (e, stackTrace) {
  //     debugPrint(
  //       'SocialReelProvider.saveOrUnsaveUserPost: Exception caught: $e',
  //     );
  //     debugPrint(
  //       'SocialReelProvider.saveOrUnsaveUserPost: StackTrace: $stackTrace',
  //     );
  //     final errorMessage = e.toString();
  //     _error = UnknownFailure(message: errorMessage);
  //     AppSnackbar.showError(errorMessage);
  //     notifyListeners();
  //     return false;
  //   }
  // }

  // Future<bool> saveOrUnsaveUserPost({required int realPostId}) async {
  //   try {
  //     final result = await _repository.saveOrUnsaveUserPost(realPostId);
  //
  //     return result.fold(
  //           (failure) {
  //         _error = failure;
  //         AppSnackbar.showError(failure.message ?? 'Error');
  //         notifyListeners();
  //         return false;
  //       },
  //             (message) {
  //           _error = null;
  //
  //           String successMessage = 'Success';
  //
  //           try {
  //             final data = (message as dynamic).data;
  //
  //             // अगर savedUser empty है → Unsave
  //             if (data?.savedUser == null || data.savedUser.isEmpty) {
  //               successMessage = 'Post unsaved successfully';
  //             } else {
  //               successMessage = 'Post saved successfully';
  //             }
  //           } catch (_) {
  //             successMessage = 'Success';
  //           }
  //
  //           AppSnackbar.showSuccess(successMessage);
  //
  //           notifyListeners();
  //           return true;
  //         }
  //         );
  //   } catch (e) {
  //     _error = UnknownFailure(message: e.toString());
  //     AppSnackbar.showError(e.toString());
  //     notifyListeners();
  //     return false;
  //   }
  // }

  Future<bool> saveOrUnsaveUserPost({required int realPostId}) async {
    try {
      final result = await _repository.saveOrUnsaveUserPost(realPostId);

      return result.fold(
        (failure) {
          _error = failure;
          AppSnackbar.showError(failure.message ?? 'Error');
          notifyListeners();
          return false;
        },
        (message) {
          _error = null;

          // // ✅ FINAL FIX - remove toast
          // AppSnackbar.showSuccess(message.toString());

          notifyListeners();
          return true;
        },
      );
    } catch (e) {
      _error = UnknownFailure(message: e.toString());
      AppSnackbar.showError(e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<bool> shareReel({
    required int realPostId,
    required bool status,
    int? shareTo,
  }) async {
    try {
      debugPrint(
        'SocialReelProvider.shareReel: Starting with realPostId: $realPostId, shareTo: $shareTo, status: $status',
      );

      // Get numeric user ID from JWT token
      int? shareBy;

      // First, try to get from JWT token
      final token = await TokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        try {
          // Decode JWT token to get user_id
          final parts = token.split('.');
          if (parts.length == 3) {
            // Decode the payload (second part)
            final payload = parts[1];
            // Add padding if needed
            String normalizedPayload = payload;
            switch (payload.length % 4) {
              case 1:
                normalizedPayload += '===';
                break;
              case 2:
                normalizedPayload += '==';
                break;
              case 3:
                normalizedPayload += '=';
                break;
            }

            // Decode base64
            final base64Decoded = base64.decode(normalizedPayload);
            final decodedString = utf8.decode(base64Decoded);
            final payloadJson =
                json.decode(decodedString) as Map<String, dynamic>;

            // Extract user_id from token payload
            final userIdFromToken = payloadJson['user_id'] as int?;
            if (userIdFromToken != null) {
              shareBy = userIdFromToken;
              debugPrint(
                'SocialReelProvider.shareReel: Got user_id from JWT token: $shareBy',
              );
            }
          }
        } catch (e) {
          debugPrint(
            'SocialReelProvider.shareReel: Error decoding JWT token: $e',
          );
        }
      }

      // Fallback: try to parse stored user ID as integer
      if (shareBy == null) {
        final userIdString = await TokenStorage.getUserId();
        debugPrint(
          'SocialReelProvider.shareReel: userIdString from storage: $userIdString',
        );

        if (userIdString != null && userIdString.isNotEmpty) {
          shareBy = int.tryParse(userIdString);
        }
      }

      if (shareBy == null) {
        debugPrint(
          'SocialReelProvider.shareReel: Could not get numeric user ID',
        );
        const errorMessage = 'User ID not found. Please login again.';
        _error = const ServerFailure(message: errorMessage, statusCode: 401);
        notifyListeners();
        return false;
      }

      debugPrint(
        'SocialReelProvider.shareReel: Calling repository with realPostId: $realPostId, shareBy: $shareBy, shareTo: $shareTo, status: $status',
      );
      final result = await _repository.shareReel(
        realPostId: realPostId,
        shareBy: shareBy,
        status: status,
        shareTo: shareTo,
      );

      return result.fold(
        (failure) {
          debugPrint(
            'SocialReelProvider.shareReel: Repository returned failure: ${failure.message}',
          );
          _error = failure;
          notifyListeners();
          return false;
        },
        (_) {
          debugPrint(
            'SocialReelProvider.shareReel: Repository returned success',
          );
          incrementReelShareCount(realPostId);
          _error = null;
          return true;
        },
      );
    } catch (e, stackTrace) {
      debugPrint('SocialReelProvider.shareReel: Exception caught: $e');
      debugPrint('SocialReelProvider.shareReel: StackTrace: $stackTrace');
      _error = UnknownFailure(message: e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<bool> giveReelDiamondCountLike({required int realPostId}) async {
    try {
      debugPrint(
        'SocialReelProvider.giveReelDiamondCountLike: Starting with realPostId: $realPostId',
      );

      final result = await _repository.giveReelDiamondCountLike(realPostId);

      return result.fold(
        (failure) {
          debugPrint(
            'SocialReelProvider.giveReelDiamondCountLike: Repository returned failure: ${failure.message}',
          );
          _error = failure;
          // Show error in snackbar (API errors are already shown by error interceptor,
          // but we show it here too in case the error interceptor didn't catch it)
          final errorMessage = failure.message ?? 'An error occurred';
          AppSnackbar.showError(errorMessage);
          notifyListeners();
          return false;
        },
        (_) {
          debugPrint(
            'SocialReelProvider.giveReelDiamondCountLike: Repository returned success',
          );
          _error = null;
          AppSnackbar.showSuccess('Diamond gift sent successfully');
          notifyListeners();
          return true;
        },
      );
    } catch (e, stackTrace) {
      debugPrint(
        'SocialReelProvider.giveReelDiamondCountLike: Exception caught: $e',
      );
      debugPrint(
        'SocialReelProvider.giveReelDiamondCountLike: StackTrace: $stackTrace',
      );
      final errorMessage = e.toString();
      _error = UnknownFailure(message: errorMessage);
      AppSnackbar.showError(errorMessage);
      notifyListeners();
      return false;
    }
  }

  Future<bool> giveReelRoseCountLike({required int realPostId}) async {
    try {
      debugPrint(
        'SocialReelProvider.giveReelRoseCountLike: Starting with realPostId: $realPostId',
      );

      final result = await _repository.giveReelRoseCountLike(realPostId);

      return result.fold(
        (failure) {
          debugPrint(
            'SocialReelProvider.giveReelRoseCountLike: Repository returned failure: ${failure.message}',
          );
          _error = failure;
          // Show error in snackbar (API errors are already shown by error interceptor,
          // but we show it here too in case the error interceptor didn't catch it)
          final errorMessage = failure.message ?? 'An error occurred';
          AppSnackbar.showError(errorMessage);
          notifyListeners();
          return false;
        },
        (_) {
          debugPrint(
            'SocialReelProvider.giveReelRoseCountLike: Repository returned success',
          );
          _error = null;
          AppSnackbar.showSuccess('Rose gift sent successfully');
          notifyListeners();
          return true;
        },
      );
    } catch (e, stackTrace) {
      debugPrint(
        'SocialReelProvider.giveReelRoseCountLike: Exception caught: $e',
      );
      debugPrint(
        'SocialReelProvider.giveReelRoseCountLike: StackTrace: $stackTrace',
      );
      final errorMessage = e.toString();
      _error = UnknownFailure(message: errorMessage);
      AppSnackbar.showError(errorMessage);
      notifyListeners();
      return false;
    }
  }

  Future<bool> reportReel({
    required int realPostId,
    required String reason,
    required String reportType,
    required String issueDescription,
    String screenshot = '',
  }) async {
    try {
      final result = await _repository.reportReel(
        realPostId: realPostId,
        reason: reason,
        reportType: reportType,
        issueDescription: issueDescription,
        screenshot: screenshot,
      );

      return result.fold(
        (failure) {
          _error = failure;
          AppSnackbar.showError(failure.message ?? 'An error occurred');
          notifyListeners();
          return false;
        },
        (_) {
          _error = null;
          notifyListeners();
          return true;
        },
      );
    } catch (e) {
      final errorMessage = e.toString();
      _error = UnknownFailure(message: errorMessage);
      AppSnackbar.showError(errorMessage);
      notifyListeners();
      return false;
    }
  }

  Future<bool> createReelReport({
    required int realPostId,
    required String description,
  }) async {
    return reportReel(
      realPostId: realPostId,
      reason: 'Other',
      reportType: 'General',
      issueDescription: description,
    );
  }

  Future<bool> createReelWhyPost({
    required int realPostId,
    required String description,
  }) async {
    try {
      debugPrint(
        'SocialReelProvider.createReelWhyPost: Starting with realPostId: $realPostId, description: $description',
      );

      // Get numeric user ID from JWT token
      int? reportBy;

      // First, try to get from JWT token
      final token = await TokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        try {
          // Decode JWT token to get user_id
          final parts = token.split('.');
          if (parts.length == 3) {
            // Decode the payload (second part)
            final payload = parts[1];
            // Add padding if needed
            String normalizedPayload = payload;
            switch (payload.length % 4) {
              case 1:
                normalizedPayload += '===';
                break;
              case 2:
                normalizedPayload += '==';
                break;
              case 3:
                normalizedPayload += '=';
                break;
            }

            // Decode base64
            final base64Decoded = base64.decode(normalizedPayload);
            final decodedString = utf8.decode(base64Decoded);
            final payloadJson =
                json.decode(decodedString) as Map<String, dynamic>;

            // Extract user_id from token payload
            final userIdFromToken = payloadJson['user_id'] as int?;
            if (userIdFromToken != null) {
              reportBy = userIdFromToken;
              debugPrint(
                'SocialReelProvider.createReelWhyPost: Got user_id from JWT token: $reportBy',
              );
            }
          }
        } catch (e) {
          debugPrint(
            'SocialReelProvider.createReelWhyPost: Error decoding JWT token: $e',
          );
        }
      }

      // Fallback: try to parse stored user ID as integer
      if (reportBy == null) {
        final userIdString = await TokenStorage.getUserId();
        debugPrint(
          'SocialReelProvider.createReelWhyPost: userIdString from storage: $userIdString',
        );

        if (userIdString != null && userIdString.isNotEmpty) {
          reportBy = int.tryParse(userIdString);
        }
      }

      if (reportBy == null) {
        debugPrint(
          'SocialReelProvider.createReelWhyPost: Could not get numeric user ID',
        );
        const errorMessage = 'User ID not found. Please login again.';
        _error = const ServerFailure(message: errorMessage, statusCode: 401);
        AppSnackbar.showError(errorMessage);
        notifyListeners();
        return false;
      }

      debugPrint(
        'SocialReelProvider.createReelWhyPost: Calling repository with realPostId: $realPostId, reportBy: $reportBy, description: $description',
      );
      final result = await _repository.createReelWhyPost(
        realPostId: realPostId,
        reportBy: reportBy,
        description: description,
      );

      return result.fold(
        (failure) {
          debugPrint(
            'SocialReelProvider.createReelWhyPost: Repository returned failure: ${failure.message}',
          );
          _error = failure;
          final errorMessage = failure.message ?? 'An error occurred';
          AppSnackbar.showError(errorMessage);
          notifyListeners();
          return false;
        },
        (_) {
          debugPrint(
            'SocialReelProvider.createReelWhyPost: Repository returned success',
          );
          _error = null;
          AppSnackbar.showSuccess('Feedback submitted successfully');
          notifyListeners();
          return true;
        },
      );
    } catch (e, stackTrace) {
      debugPrint('SocialReelProvider.createReelWhyPost: Exception caught: $e');
      debugPrint(
        'SocialReelProvider.createReelWhyPost: StackTrace: $stackTrace',
      );
      final errorMessage = e.toString();
      _error = UnknownFailure(message: errorMessage);
      AppSnackbar.showError(errorMessage);
      notifyListeners();
      return false;
    }
  }

  Future<bool> createPostToPromote({
    required int reelId,
    required int promotionDays,
    required int promotionAmount,
    String referenceNumber = '',
    Map<String, dynamic> metadata = const {},
    String paymentMethodId = '',
  }) async {
    try {
      debugPrint(
        'SocialReelProvider.createPostToPromote: reelId: $reelId, promotionDays: $promotionDays, promotionAmount: $promotionAmount',
      );
      final result = await _repository.createPostToPromote(
        reelId: reelId,
        promotionDays: promotionDays,
        promotionAmount: promotionAmount,
        referenceNumber: referenceNumber,
        metadata: metadata,
        paymentMethodId: paymentMethodId,
      );
      return result.fold(
        (failure) {
          _error = failure;
          final errorMessage = failure.message ?? 'An error occurred';
          AppSnackbar.showError(errorMessage);
          notifyListeners();
          return false;
        },
        (_) {
          _error = null;
          AppSnackbar.showSuccess('Reel promoted successfully');
          notifyListeners();
          return true;
        },
      );
    } catch (e, stackTrace) {
      debugPrint('SocialReelProvider.createPostToPromote: Exception: $e');
      debugPrint('StackTrace: $stackTrace');
      _error = UnknownFailure(message: e.toString());
      AppSnackbar.showError('Something went wrong. Please try again.');
      notifyListeners();
      return false;
    }
  }

  Future<bool> createReel({
    required String title,
    required String description,
    required List<String> image,
    required String emoji,
    required List<String> videoUrl,
    required String coverImage,
    required bool status,
    String? reelType,
    String? songs,
    String? caption,
    String? hashtag,
    String? shoppingDealsItemId,
    List<String>? tagged,
    String? deviceInfo,
    String? moodBackground,
    String? emotionTag,
    ContentType? contentType,
    bool? voteEnabled,
    List<String>? voteOptions,
    String? voteExpiry,
  }) async {
    try {
      debugPrint('SocialReelProvider.createReel: Starting with title: $title');

      final params = CreateReelParams(
        title: title,
        description: description,
        image: image,
        emoji: emoji,
        videoUrl: videoUrl,
        coverImage: coverImage,
        status: status,
        reelType: reelType,
        songs: songs,
        caption: caption,
        hashtag: hashtag,
        shoppingDealsItemId: shoppingDealsItemId,
        tagged: tagged,
        deviceInfo: deviceInfo,
        moodBackground: moodBackground,
        emotionTag: emotionTag,
        contentType: contentType,
        voteEnabled: voteEnabled,
        voteOptions: voteOptions,
        voteExpiry: voteExpiry,
      );

      final result = await _createReel(params);

      return result.fold(
        (failure) {
          debugPrint(
            'SocialReelProvider.createReel: Use case returned failure: ${failure.message}',
          );
          _error = failure;
          final errorMessage = failure.message ?? 'An error occurred';
          AppSnackbar.showError(errorMessage);
          notifyListeners();
          return false;
        },
        (_) {
          debugPrint(
            'SocialReelProvider.createReel: Use case returned success',
          );
          _error = null;
          notifyListeners();
          return true;
        },
      );
    } catch (e, stackTrace) {
      debugPrint('SocialReelProvider.createReel: Exception caught: $e');
      debugPrint('SocialReelProvider.createReel: StackTrace: $stackTrace');
      final errorMessage = e.toString();
      _error = UnknownFailure(message: errorMessage);
      AppSnackbar.showError(errorMessage);
      notifyListeners();
      return false;
    }
  }

  Future<bool> createReShareReel({
    String? sharePostId,
    required String title,
    required String description,
    required List<String> image,
    required String emoji,
    required List<String> videoUrl,
    required String coverImage,
    required bool status,
    String? reelType,
    String? shoppingDealsItemId,
    String? trackId,
    List<String>? tagged,
    String? songs,
    String? hashtag,
    String? caption,
  }) async {
    try {
      debugPrint(
        'SocialReelProvider.createReShareReel: Starting with title: $title, sharePostId: $sharePostId',
      );

      final params = CreateReShareReelParams(
        sharePostId: sharePostId,
        title: title,
        description: description,
        image: image,
        emoji: emoji,
        videoUrl: videoUrl,
        coverImage: coverImage,
        status: status,
        reelType: reelType,
        shoppingDealsItemId: shoppingDealsItemId,
        trackId: trackId,
        tagged: tagged,
        songs: songs,
        hashtag: hashtag,
        caption: caption,
      );

      final result = await _repository.createReShareReel(params);

      return result.fold(
        (failure) {
          debugPrint(
            'SocialReelProvider.createReShareReel: Repository returned failure: ${failure.message}',
          );
          _error = failure;
          final errorMessage = failure.message ?? 'An error occurred';
          AppSnackbar.showError(errorMessage);
          notifyListeners();
          return false;
        },
        (_) {
          debugPrint(
            'SocialReelProvider.createReShareReel: Repository returned success',
          );
          _error = null;
          AppSnackbar.showSuccess('Reel reshared successfully');
          notifyListeners();
          return true;
        },
      );
    } catch (e, stackTrace) {
      debugPrint('SocialReelProvider.createReShareReel: Exception caught: $e');
      debugPrint(
        'SocialReelProvider.createReShareReel: StackTrace: $stackTrace',
      );
      final errorMessage = e.toString();
      _error = UnknownFailure(message: errorMessage);
      AppSnackbar.showError(errorMessage);
      notifyListeners();
      return false;
    }
  }

  Future<bool> voteOnReel({
    required int realPostId,
    required String option,
  }) async {
    try {
      debugPrint(
        'SocialReelProvider.voteOnReel: Starting with realPostId: $realPostId, option: $option',
      );

      final reelIndex = _reels.indexWhere((r) => r.realPostId == realPostId);
      if (reelIndex != -1) {
        final reel = _reels[reelIndex];

        // Prevent multiple votes
        if (reel.votedByMe == true) {
          AppSnackbar.showError('You have already voted on this reel');
          return false;
        }

        // Prevent voting after expiry
        if (reel.voteExpiry != null && reel.voteExpiry!.isNotEmpty) {
          final expiry = DateTime.tryParse(reel.voteExpiry!);
          if (expiry != null && DateTime.now().isAfter(expiry)) {
            AppSnackbar.showError('Voting period has ended for this reel');
            return false;
          }
        }
      }

      final result = await _repository.voteOnReel(
        realPostId: realPostId,
        option: option,
        status: true,
      );

      return result.fold(
        (failure) {
          debugPrint(
            'SocialReelProvider.voteOnReel: Repository returned failure: ${failure.message}',
          );
          _error = failure;
          final errorMessage = failure.message ?? 'Failed to vote on reel';
          AppSnackbar.showError(errorMessage);
          notifyListeners();
          return false;
        },
        (_) {
          debugPrint(
            'SocialReelProvider.voteOnReel: Repository returned success',
          );
          _error = null;
          AppSnackbar.showSuccess('Vote cast successfully');
          // Update vote count and summary locally
          final index = _reels.indexWhere((r) => r.realPostId == realPostId);
          if (index != -1) {
            final reel = _reels[index];
            // Build updated vote summary map
            Map<String, int>? updatedSummary;
            if (reel.voteSummary != null) {
              updatedSummary = Map<String, int>.from(reel.voteSummary!);
            } else {
              updatedSummary = <String, int>{};
            }
            // Normalise option key as-is (backend should use same casing)
            final optionKey = option;
            updatedSummary[optionKey] = (updatedSummary[optionKey] ?? 0) + 1;
            updatedSummary['total'] = (updatedSummary['total'] ?? 0) + 1;

            _reels[index] = ReelModel(
              id: reel.id,
              title: reel.title,
              description: reel.description,
              image: reel.image,
              emoji: reel.emoji,
              videoUrl: reel.videoUrl,
              coverImage: reel.coverImage,
              status: reel.status,
              createdAt: reel.createdAt,
              updatedAt: reel.updatedAt,
              reelType: reel.reelType,
              songs: reel.songs,
              trackId: reel.trackId,
              songImage: reel.songImage,
              caption: reel.caption,
              hashtag: reel.hashtag,
              businessTags: reel.businessTags,
              createdBy: reel.createdBy,
              updatedBy: reel.updatedBy,
              realPostId: reel.realPostId,
              totalRemix: reel.totalRemix,
              totalLike: reel.totalLike,
              totalComment: reel.totalComment,
              totalGifts: reel.totalGifts,
              totalShare: reel.totalShare,
              senderName: reel.senderName,
              senderLogo: reel.senderLogo,
              senderBio: reel.senderBio,
              isFollowedByMe: reel.isFollowedByMe,
              challenName: reel.challenName,
              isProductToBuy: reel.isProductToBuy,
              postType: reel.postType,
              reShare: reel.reShare,
              roseCount: reel.roseCount,
              diamondCount: reel.diamondCount,
              likedByMe: reel.likedByMe,
              realPostLikeId: reel.realPostLikeId,
              voteEnabled: reel.voteEnabled,
              voteOptions: reel.voteOptions,
              voteExpiry: reel.voteExpiry,
              voteCount: reel.voteCount,
              votedByMe: true,
              totalVote: (reel.totalVote ?? reel.voteCount ?? 0) + 1,
              myVote: option,
              voteSummary: updatedSummary,
              contentType: reel.contentType,
              isEffectApplied: reel.isEffectApplied,
              effectName: reel.effectName,
              effectImage: reel.effectImage,
              viewCount: reel.viewCount,
            );
          }
          notifyListeners();
          return true;
        },
      );
    } catch (e, stackTrace) {
      debugPrint('SocialReelProvider.voteOnReel: Exception caught: $e');
      debugPrint('SocialReelProvider.voteOnReel: StackTrace: $stackTrace');
      final errorMessage = e.toString();
      _error = UnknownFailure(message: errorMessage);
      AppSnackbar.showError(errorMessage);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteReel({required String reelId, bool? isVideo}) async {
    try {
      debugPrint(
        'SocialReelProvider.deleteReel: Starting with reelId: $reelId',
      );

      // Resolve isVideo from local reel if not provided
      bool isVideoPost = isVideo ?? false;
      if (isVideo == null) {
        final idx = _reels.indexWhere((r) => r.id == reelId);
        if (idx >= 0) {
          isVideoPost = _reels[idx].videoUrl.isNotEmpty;
        }
      }

      final result = await _repository.deleteReel(reelId);

      return result.fold(
        (failure) {
          debugPrint(
            'SocialReelProvider.deleteReel: Repository returned failure: ${failure.message}',
          );
          _error = failure;
          final errorMessage = failure.message ?? 'Failed to delete reel';
          AppSnackbar.showError(errorMessage);
          notifyListeners();
          return false;
        },
        (_) {
          debugPrint(
            'SocialReelProvider.deleteReel: Repository returned success',
          );
          _error = null;
          // Remove the reel from local list
          _reels.removeWhere((reel) => reel.id == reelId);
          _feedContentRevision++;
          final message = isVideoPost
              ? 'Video deleted successfully'
              : 'Photo deleted successfully';
          AppSnackbar.showSuccess(message);
          notifyListeners();
          return true;
        },
      );
    } catch (e, stackTrace) {
      debugPrint('SocialReelProvider.deleteReel: Exception caught: $e');
      debugPrint('SocialReelProvider.deleteReel: StackTrace: $stackTrace');
      final errorMessage = e.toString();
      _error = UnknownFailure(message: errorMessage);
      AppSnackbar.showError(errorMessage);
      notifyListeners();
      return false;
    }
  }
}
