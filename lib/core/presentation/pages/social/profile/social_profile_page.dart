import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/error/failures.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/providers/profile/profile_provider.dart';
import 'package:mr_amani_customer_app/core/template_api/template_model.dart';
import 'package:mr_amani_customer_app/core/template_api/template_service.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/utils/audio_post_utils.dart';
import 'package:mr_amani_customer_app/core/utils/profile_content_cache.dart';
import 'package:mr_amani_customer_app/core/utils/profile_grid_refresh_notifier.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/user_initials_avatar.dart';
import 'package:mr_amani_customer_app/core/services/global_feed_playback.dart';
import 'package:mr_amani_customer_app/core/widgets/video_thumbnail_widget.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/reel_draft/data/models/reel_draft_model.dart';
import 'package:mr_amani_customer_app/features/reel_draft/domain/repositories/reel_draft_repository.dart';
import 'package:mr_amani_customer_app/features/reel_draft/domain/usecases/delete_reel_draft.dart';
import 'package:mr_amani_customer_app/features/reel_draft/domain/usecases/get_reel_drafts_by_auth.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/reel_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/repositories/social_reel_repository.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/get_reels_by_auth.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/features/social_rooms/data/models/room_model.dart';
import 'package:mr_amani_customer_app/features/social_rooms/domain/repositories/room_repository.dart';
import 'package:mr_amani_customer_app/features/social_rooms/domain/usecases/get_rooms_by_auth.dart';
import 'package:mr_amani_customer_app/features/user_profile/domain/entities/user_profile.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shimmer/shimmer.dart';

import '../other/social_qr_code_dialog.dart';

/// Maps a [ReelDraftModel] to a lightweight [ReelModel] so draft previews can
/// reuse the same gallery tile / open-for-edit UI as real posts.
extension ReelDraftMapping on ReelDraftModel {
  ReelModel toPreviewReelModel() {
    return ReelModel(
      id: id ?? '',
      challengeType: challengeType,
      title: title,
      description: description,
      image: image,
      emoji: emoji,
      videoUrl: videoUrl,
      coverImage: coverImage,
      status: status,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}

/// Helper function to check if a URL is a video URL.
bool _isVideoUrl(String url) {
  final lowerUrl = url.toLowerCase();
  return lowerUrl.endsWith('.mp4') ||
      lowerUrl.endsWith('.mov') ||
      lowerUrl.endsWith('.avi') ||
      lowerUrl.endsWith('.mkv') ||
      lowerUrl.endsWith('.webm') ||
      lowerUrl.endsWith('.flv') ||
      lowerUrl.endsWith('.wmv');
}

class SocialProfilePage extends StatefulWidget {
  const SocialProfilePage({
    super.key,
    this.showBottomNav = true,
    this.shouldRefresh = false,
  });

  final bool showBottomNav;
  final bool shouldRefresh;

  @override
  State<SocialProfilePage> createState() => _SocialProfilePageState();
}

class _SocialProfilePageState extends State<SocialProfilePage>
    with TickerProviderStateMixin {
  // Posts state
  List<ReelModel> _posts = [];
  bool _isLoadingPosts = false;
  String? _postsError;

  // Derived post subsets, recomputed only whenever `_posts` changes
  // (see _recomputeDerivedPostLists) instead of on every build().
  List<ReelModel> _videoPosts = [];
  List<ReelModel> _imagePosts = [];
  List<ReelModel> _audioPosts = [];
  List<ReelModel> _privatePosts = [];

  // Rooms state
  List<RoomModel> _rooms = [];
  bool _isLoadingRooms = false;
  String? _roomsError;

  // Saved reels state
  List<ReelModel> _savedReels = [];
  bool _isLoadingSavedReels = false;
  String? _savedReelsError;

  // Drafts state
  List<ReelDraftModel> _drafts = [];
  bool _isLoadingDrafts = false;
  String? _draftsError;

  // Delete state
  bool _isDeletingPost = false;

  // Use cases for fetching data
  final GetReelsByAuth _getReelsByAuth = sl<GetReelsByAuth>();
  final GetRoomsByAuth _getRoomsByAuth = sl<GetRoomsByAuth>();
  final GetReelDraftsByAuth _getReelDraftsByAuth = sl<GetReelDraftsByAuth>();
  final DeleteReelDraft _deleteReelDraft = sl<DeleteReelDraft>();
  final SocialReelRepository _reelRepository = sl<SocialReelRepository>();

  bool _hasInitialized = false;
  int _lastProfileSessionGeneration = 0;
  bool _hasRetriedProfile = false;

  late final TabController _tabController;
  final ScrollController _scrollController = ScrollController();

  int _currentPage = 1;
  final int _limit = 20;
  bool _hasMore = true;

  /// Saved templates
  List<TemplateModel> _savedTemplates = [];
  bool _isLoadingSavedTemplates = false;
  String? _savedTemplatesError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 8, vsync: this);

    _scrollController.addListener(() {
      final position = _scrollController.position;
      // Trigger pagination before the user hits the bottom (~60% scrolled).
      if (position.pixels >= position.maxScrollExtent * 0.6) {
        loadMorePosts();
      }
    });

    ProfileGridRefreshNotifier.instance.addListener(
      _onProfileGridRefreshRequested,
    );
    // Note: Profile data is loaded via loadPageData() when the page becomes visible.
  }

  @override
  void didUpdateWidget(SocialProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Handle shouldRefresh parameter change (e.g. returning from create post/story).
    if (widget.shouldRefresh && !oldWidget.shouldRefresh) {
      refreshIncremental();
    }
  }

  @override
  void dispose() {
    ProfileGridRefreshNotifier.instance.removeListener(
      _onProfileGridRefreshRequested,
    );
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------
  // Session / cache handling
  // ---------------------------------------------------------------------

  void _onProfileGridRefreshRequested() {
    if (!mounted || !_hasInitialized) return;
    _currentPage = 1;
    _hasMore = true;
    refreshIncremental();
  }

  void _onProfileSessionChanged() {
    _hasInitialized = false;
    _currentPage = 1;
    _hasMore = true;
    setState(() {
      _posts = [];
      _rooms = [];
      _savedReels = [];
      _drafts = [];
      _savedTemplates = [];
      _postsError = null;
      _roomsError = null;
      _savedReelsError = null;
      _draftsError = null;
      _savedTemplatesError = null;
      _recomputeDerivedPostLists();
    });
  }

  void _syncProfileSessionIfNeeded(ProfileProvider profileProvider) {
    final generation = profileProvider.profileSessionGeneration;
    if (generation == _lastProfileSessionGeneration) return;
    _lastProfileSessionGeneration = generation;
    _onProfileSessionChanged();
  }

  void _restoreFromCacheIfAvailable() {
    if (!ProfileContentCache.isValid) return;

    setState(() {
      if (ProfileContentCache.posts != null) {
        _posts = List<ReelModel>.from(ProfileContentCache.posts!);
      }
      if (ProfileContentCache.rooms != null) {
        _rooms = List<RoomModel>.from(ProfileContentCache.rooms!);
      }
      if (ProfileContentCache.savedReels != null) {
        _savedReels = List<ReelModel>.from(ProfileContentCache.savedReels!);
      }
      if (ProfileContentCache.drafts != null) {
        _drafts = List<ReelDraftModel>.from(ProfileContentCache.drafts!);
      }
      if (ProfileContentCache.savedTemplates != null) {
        _savedTemplates = List<TemplateModel>.from(
          ProfileContentCache.savedTemplates!,
        );
      }
      _recomputeDerivedPostLists();
    });
  }

  void _persistToCache() {
    ProfileContentCache.save(
      posts: _posts,
      rooms: _rooms,
      savedReels: _savedReels,
      drafts: _drafts,
      savedTemplates: _savedTemplates,
    );
  }

  /// Recomputes the video/image/audio/private post subsets from `_posts`.
  /// Call this any time `_posts` is reassigned, instead of filtering inline
  /// inside build() (which used to run on every rebuild of this State).
  void _recomputeDerivedPostLists() {
    _videoPosts = _posts
        .where((p) => p.videoUrl.isNotEmpty && !_isAudioPost(p))
        .toList();
    _imagePosts = _posts
        .where(
          (p) => p.image.isNotEmpty && p.videoUrl.isEmpty && !_isAudioPost(p),
        )
        .toList();
    _audioPosts = _posts.where(_isAudioPost).toList();
    _privatePosts = _posts.where((p) => p.isVisibility == false).toList();
  }

  bool _isAudioPost(ReelModel post) => AudioPostUtils.isReelAudioPost(
    songImage: post.songImage,
    postType: post.postType,
    songs: post.songs,
    videoUrls: post.videoUrl,
    imageUrls: post.image,
  );

  // ---------------------------------------------------------------------
  // Page lifecycle: initial load / refresh / incremental refresh
  // ---------------------------------------------------------------------

  /// Called when page becomes visible to load data.
  void loadPageData() {
    if (!mounted) return;

    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    _syncProfileSessionIfNeeded(profileProvider);

    if (_hasInitialized) return;
    _hasInitialized = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (profileProvider.userProfile != null) {
        _restoreFromCacheIfAvailable();
      }

      profileProvider.loadProfile(forceRefresh: true);

      final hasCachedGrid = ProfileContentCache.isValid && _posts.isNotEmpty;
      _loadPosts(showLoading: !hasCachedGrid);
      _loadSavedReels(showLoading: _savedReels.isEmpty);
      _loadSavedTemplates(showLoading: _savedTemplates.isEmpty);
      _loadDrafts(showLoading: _drafts.isEmpty);
    });
  }

  /// Soft refresh when returning to profile — keeps cached UI visible.
  void refreshData() {
    if (!mounted) return;

    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    _syncProfileSessionIfNeeded(profileProvider);

    if (!_hasInitialized) {
      loadPageData();
      return;
    }

    _currentPage = 1;
    _hasMore = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      profileProvider.loadProfile(forceRefresh: true);
      _loadPosts(showLoading: false);
      _loadSavedReels(showLoading: false);
      _loadSavedTemplates(showLoading: false);
      _loadDrafts(showLoading: false);
    });
  }

  /// Refresh only incremental changes (used after creating/deleting content).
  void refreshIncremental() {
    if (!mounted) return;

    _currentPage = 1;
    _hasMore = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      try {
        final profileProvider = Provider.of<ProfileProvider>(
          context,
          listen: false,
        );
        profileProvider.loadProfile(forceRefresh: true);

        _refreshPostsIncremental();
        _refreshSavedReelsIncremental();
        _refreshDraftsIncremental();
      } catch (e) {
        debugPrint('SocialProfilePage.refreshIncremental: Error - $e');
      }
    });
  }

  Future<void> _refreshProfile() async {
    if (!mounted) return;

    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );
    await profileProvider.loadProfile(forceRefresh: true);

    await Future.wait([
      _loadPosts(),
      _loadSavedReels(),
      _loadSavedTemplates(),
      _loadDrafts(),
    ]);
  }

  // ---------------------------------------------------------------------
  // Posts
  // ---------------------------------------------------------------------

  Future<void> _loadPosts({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoadingPosts = true;
        _postsError = null;
        _currentPage = 1;
        _hasMore = true;
      });
    } else {
      _postsError = null;
      _currentPage = 1;
      _hasMore = true;
    }

    try {
      final params = GetReelsByAuthParams(
        page: _currentPage,
        limit: _limit,
        status: true,
        sortBy: 'created_at',
        sortOrder: 'desc',
      );

      final result = await _getReelsByAuth(params);

      if (!mounted) return;

      result.fold(
        (failure) {
          debugPrint('SocialProfilePage._loadPosts: ${failure.message}');
          setState(() {
            _isLoadingPosts = false;
            _postsError = _mapFailureToMessage(failure);
          });
        },
        (response) {
          final data = response.data;
          setState(() {
            _isLoadingPosts = false;
            _posts = List.from(data);
            _hasMore = data.length == _limit;
            _sortPostsByPin();
            _recomputeDerivedPostLists();
            _persistToCache();
          });
        },
      );
    } catch (e, stack) {
      debugPrint('SocialProfilePage._loadPosts: Exception - $e\n$stack');
      if (!mounted) return;
      setState(() {
        _isLoadingPosts = false;
        _postsError = 'Something went wrong';
      });
    }
  }

  Future<void> _refreshPostsIncremental() async {
    if (_isLoadingPosts) return;

    try {
      final params = GetReelsByAuthParams(
        page: _currentPage,
        limit: _limit,
        status: true,
        sortBy: 'created_at',
        sortOrder: 'desc',
      );

      final result = await _getReelsByAuth(params);

      if (!mounted) return;

      result.fold(
        (failure) {
          debugPrint(
            'SocialProfilePage._refreshPostsIncremental: ${failure.message}',
          );
        },
        (response) {
          final newData = response.data;
          setState(() {
            if (_currentPage == 1) {
              _posts = newData;
            } else {
              _posts.addAll(newData);
            }
            _hasMore = newData.length == _limit;
            _sortPostsByPin();
            _recomputeDerivedPostLists();
            _persistToCache();
          });
        },
      );
    } catch (e) {
      debugPrint('SocialProfilePage._refreshPostsIncremental: Exception - $e');
    }
  }

  void _sortPostsByPin() {
    _posts = List.from(_posts)
      ..sort((a, b) {
        final aPin = (a.pinVideo ?? false) ? 1 : 0;
        final bPin = (b.pinVideo ?? false) ? 1 : 0;
        return bPin.compareTo(aPin);
      });
  }

  Future<void> loadMorePosts() async {
    if (!_hasMore || _isLoadingPosts) return;

    setState(() => _isLoadingPosts = true);
    _currentPage++;
    await _refreshPostsIncremental();
    if (mounted) setState(() => _isLoadingPosts = false);
  }

  // ---------------------------------------------------------------------
  // Rooms
  // ---------------------------------------------------------------------

  Future<void> _loadRooms({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoadingRooms = true;
        _roomsError = null;
      });
    } else {
      _roomsError = null;
    }

    const params = GetRoomsByAuthParams(
      page: 1,
      limit: 10,
      status: true,
      sortBy: 'created_at',
      sortOrder: 'desc',
    );

    final result = await _getRoomsByAuth(params);

    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() {
          _isLoadingRooms = false;
          _roomsError = _mapFailureToMessage(failure);
        });
      },
      (response) {
        setState(() {
          _isLoadingRooms = false;
          _rooms = response.data;
          _persistToCache();
        });
      },
    );
  }

  Future<void> _refreshRoomsIncremental() async {
    if (_isLoadingRooms) return;

    try {
      const params = GetRoomsByAuthParams(
        page: 1,
        limit: 10,
        status: true,
        sortBy: 'created_at',
        sortOrder: 'desc',
      );

      final result = await _getRoomsByAuth(params);

      if (!mounted) return;

      result.fold(
        (failure) {
          debugPrint(
            'SocialProfilePage._refreshRoomsIncremental: ${failure.message}',
          );
        },
        (response) {
          setState(() {
            _rooms = response.data;
            _persistToCache();
          });
        },
      );
    } catch (e) {
      debugPrint('SocialProfilePage._refreshRoomsIncremental: Exception - $e');
    }
  }

  // ---------------------------------------------------------------------
  // Saved reels / templates
  // ---------------------------------------------------------------------

  Future<void> _loadSavedReels({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoadingSavedReels = true;
        _savedReelsError = null;
      });
    } else {
      _savedReelsError = null;
    }
    _loadSavedTemplates(showLoading: showLoading && _savedTemplates.isEmpty);

    final result = await _reelRepository.getSavedReelsByAuth();

    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() {
          _isLoadingSavedReels = false;
          _savedReelsError = _mapFailureToMessage(failure);
        });
      },
      (response) {
        setState(() {
          _isLoadingSavedReels = false;
          _savedReels = response.data;
          _persistToCache();
        });
      },
    );
  }

  Future<void> _refreshSavedReelsIncremental() async {
    if (_isLoadingSavedReels) return;

    try {
      final result = await _reelRepository.getSavedReelsByAuth();

      if (!mounted) return;

      result.fold(
        (failure) {
          debugPrint(
            'SocialProfilePage._refreshSavedReelsIncremental: ${failure.message}',
          );
        },
        (response) {
          setState(() {
            _savedReels = response.data;
            _persistToCache();
          });
        },
      );
    } catch (e) {
      debugPrint(
        'SocialProfilePage._refreshSavedReelsIncremental: Exception - $e',
      );
    }
  }

  Future<void> _loadSavedTemplates({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoadingSavedTemplates = true;
        _savedTemplatesError = null;
      });
    } else {
      _savedTemplatesError = null;
    }

    try {
      final token = await TokenStorage.getAccessToken();
      final data = await TemplateService().getSavedTemplates(token);

      if (!mounted) return;
      setState(() {
        _savedTemplates = data;
        _isLoadingSavedTemplates = false;
        _persistToCache();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingSavedTemplates = false;
        _savedTemplatesError = 'Failed to load templates';
      });
    }
  }

  // ---------------------------------------------------------------------
  // Drafts
  // ---------------------------------------------------------------------

  Future<void> _loadDrafts({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoadingDrafts = true;
        _draftsError = null;
      });
    } else {
      _draftsError = null;
    }

    const params = GetReelDraftsByAuthParams(
      page: 1,
      limit: 10,
      status: true,
      sortBy: 'created_at',
      sortOrder: 'desc',
    );

    final result = await _getReelDraftsByAuth(params);

    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() {
          _isLoadingDrafts = false;
          _draftsError = _mapFailureToMessage(failure);
        });
      },
      (response) {
        setState(() {
          _isLoadingDrafts = false;
          _drafts = response.data;
          _persistToCache();
        });
      },
    );
  }

  Future<void> _refreshDraftsIncremental() async {
    if (_isLoadingDrafts) return;

    try {
      const params = GetReelDraftsByAuthParams(page: 1, limit: 50);
      final result = await _getReelDraftsByAuth(params);

      if (!mounted) return;

      result.fold(
        (failure) {
          debugPrint(
            'SocialProfilePage._refreshDraftsIncremental: ${failure.message}',
          );
        },
        (response) {
          setState(() {
            _drafts = response.data;
            _persistToCache();
          });
        },
      );
    } catch (e) {
      debugPrint('SocialProfilePage._refreshDraftsIncremental: Exception - $e');
    }
  }

  void _showDraftOptionsBottomSheet(
    BuildContext context,
    ReelDraftModel draft,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _DraftOptionsBottomSheet(
        draft: draft,
        onOpen: () {
          Navigator.pop(context);
          _handleOpenDraft(context, draft);
        },
        onRemove: () {
          Navigator.pop(context);
          _deleteDraft(context, draft);
        },
      ),
    );
  }

  // void _handleOpenDraft(BuildContext context, ReelDraftModel draft) {
  //   // Reuse the existing edit flow in SocialCreatePostPage (it expects a
  //   // ReelModel for postToEdit), mapped from the draft.
  //   context.push(
  //     AppRoutes.socialCreatePost,
  //     extra: {
  //       'postToEdit': draft.toPreviewReelModel(),
  //       'reelDraftPostId': draft.reelDraftPostId,
  //     },
  //   );
  // }
  void _handleOpenDraft(BuildContext context, ReelDraftModel draft) {
    /// Challenge Drafts
    if (draft.challengeType != null && draft.challengeType!.isNotEmpty) {
      switch (draft.challengeType) {
        case "QuickVote":
          context.push(
            AppRoutes.socialCreateQuickVoteChallenge,
            extra: {
              "title": "Quick Vote",
              "challengeType": ChallengeType.quickVote,
              "draft": draft,
              "reelDraftPostId": draft.reelDraftPostId,
              "isEdit": true,
            },
          );
          return;

        case "VSChallenge":
          context.push(
            AppRoutes.socialCreateVsChallenge,
            extra: {
              "title": "Vs Challenge",
              "challengeType": ChallengeType.vsChallenge,
              "draft": draft,
              "reelDraftPostId": draft.reelDraftPostId,
              "isEdit": true,
            },
          );
          return;

        case "Rating":
          context.push(
            AppRoutes.createRatingChallenge,
            extra: {
              "title": "Rating",
              "challengeType": ChallengeType.rating,
              "draft": draft,
              "reelDraftPostId": draft.reelDraftPostId,
              "isEdit": true,
            },
          );
          return;

        case "Opinion":
          context.push(
            AppRoutes.createOpinion,
            extra: {
              "title": "Opinion",
              "challengeType": ChallengeType.opinion,

              "draft": draft,
              "reelDraftPostId": draft.reelDraftPostId,
              "isEdit": true,
            },
          );
          return;

        case "Local":
          context.push(
            AppRoutes.createLocal,
            extra: {
              "title": "Local",
              "challengeType": ChallengeType.local,

              "draft": draft,
              "reelDraftPostId": draft.reelDraftPostId,
              "isEdit": true,
            },
          );
          return;

        case "Business":
          context.push(
            AppRoutes.createBusiness,
            extra: {
              "title": "Business",
              "challengeType": ChallengeType.business,
              "draft": draft,
              "reelDraftPostId": draft.reelDraftPostId,
              "isEdit": true,
            },
          );
          return;
      }
    }

    /// Post Draft
    context.push(
      AppRoutes.socialCreatePost,
      extra: {
        "postToEdit": draft.toPreviewReelModel(),
        "reelDraftPostId": draft.reelDraftPostId,
      },
    );
  }
  Future<void> _deleteDraft(BuildContext context, ReelDraftModel draft) async {
    final reelDraftPostId = draft.reelDraftPostId;
    if (reelDraftPostId == null) return;

    setState(() => _isDeletingPost = true);

    final result = await _deleteReelDraft(reelDraftPostId);

    if (!mounted) return;
    setState(() => _isDeletingPost = false);

    result.fold(
      (failure) {
        final message =
            _mapFailureToMessage(failure) ?? 'Failed to delete draft';
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          AppSnackbar.showError(message, context: context);
        });
      },
      (_) {
        _refreshDraftsIncremental();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          AppSnackbar.showSuccess(
            'Draft deleted successfully',
            context: context,
          );
        });
      },
    );
  }

  // ---------------------------------------------------------------------
  // Navigation / engagement updates
  // ---------------------------------------------------------------------

  Future<void> _navigateToSinglePost(
    BuildContext context,
    ReelModel post,
    int index,
    List<ReelModel> posts,
  ) async {
    if (post.realPostId == null) return;
    await GlobalFeedPlayback.suspendHomeFeed();
    if (!context.mounted) return;
    final result = await context.push<Object?>(
      AppRoutes.socialPostsScroll,
      extra: {'posts': posts, 'initialIndex': index},
    );
    if (!mounted) return;
    _applyPostEngagementUpdates(result);
    unawaited(
      Provider.of<ProfileProvider>(
        context,
        listen: false,
      ).loadProfile(forceRefresh: true),
    );
  }

  int? _intFromEngagementUpdate(Map<dynamic, dynamic> update, String key) {
    final value = update[key];
    return value is int ? value : null;
  }

  void _applyPostEngagementUpdates(Object? result) {
    if (result is! Map) return;

    ReelModel applyUpdate(ReelModel post, Map<dynamic, dynamic> rawUpdate) {
      return post.copyWith(
        totalLike: _intFromEngagementUpdate(rawUpdate, 'likes'),
        totalComment: _intFromEngagementUpdate(rawUpdate, 'comments'),
        totalSaves: _intFromEngagementUpdate(rawUpdate, 'saves'),
        likedByMe: rawUpdate['isLiked'] is bool
            ? rawUpdate['isLiked'] as bool
            : post.likedByMe,
        realPostLikeId: rawUpdate['realPostLikeId'] as int?,
      );
    }

    var hasChanges = false;
    List<ReelModel> applyToList(List<ReelModel> source) {
      return source.map((post) {
        final realPostId = post.realPostId;
        if (realPostId == null) return post;

        final rawUpdate = result[realPostId];
        if (rawUpdate is! Map) return post;

        hasChanges = true;
        return applyUpdate(post, rawUpdate);
      }).toList();
    }

    final updatedPosts = applyToList(_posts);
    final updatedSavedReels = applyToList(_savedReels);

    if (!hasChanges || !mounted) return;
    setState(() {
      _posts = updatedPosts;
      _savedReels = updatedSavedReels;
      _recomputeDerivedPostLists();
      _persistToCache();
    });
  }

  String? _mapFailureToMessage(Failure failure) {
    if (failure is ServerFailure) return failure.message;
    if (failure is NetworkFailure) return failure.message;
    return 'An unexpected error occurred';
  }

  // ---------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, _) {
        final userProfile = profileProvider.userProfile;

        if (userProfile == null) {
          return _buildProfileUnavailable(
            context: context,
            localizations: localizations,
            profileProvider: profileProvider,
          );
        }

        final first = userProfile.firstName.trim();
        final last = userProfile.lastName.trim();
        final displayName = '$first $last'.trim();

        final bio = userProfile.bio;
        final persona = userProfile.personType;

        final editLabel =
            localizations.translate('socialProfileEdit') ?? 'Edit';
        final shareLabel =
            localizations.translate('socialProfileShare') ?? 'Share & Earn';

        final profileImagePath = profileProvider.profileImagePath;
        final hasProfileImage =
            profileImagePath.isNotEmpty && profileImagePath.startsWith('http');

        var firstName = userProfile.firstName;
        var lastName = userProfile.lastName;

        if (firstName.isEmpty && lastName.isEmpty && displayName.isNotEmpty) {
          final parts = displayName.trim().split(RegExp(r'\s+'));
          firstName = parts.isNotEmpty ? parts.first : '';
          lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
        }

        // Retry once if the profile came back with no engagement counts —
        // this can happen right after some backend writes.
        if (!_hasRetriedProfile &&
            userProfile.postCount == null &&
            userProfile.likeCount == null) {
          _hasRetriedProfile = true;
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) profileProvider.loadProfile(forceRefresh: true);
          });
        }

        return _buildContent(
          context: context,
          localizations: localizations,
          profileProvider: profileProvider,
          userProfile: userProfile,
          name: displayName,
          firstName: firstName,
          lastName: lastName,
          bio: bio,
          persona: persona,
          editLabel: editLabel,
          shareLabel: shareLabel,
          hasProfileImage: hasProfileImage,
          profileImagePath: profileImagePath,
        );
      },
    );
  }

  Widget _buildProfileUnavailable({
    required BuildContext context,
    required AppLocalizations localizations,
    required ProfileProvider profileProvider,
  }) {
    final errorMessage = profileProvider.errorMessage;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: profileProvider.isLoading
            ? const ThemedLoader()
            : Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      errorMessage?.isNotEmpty == true
                          ? errorMessage!
                          : 'Unable to load profile',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textPrimaryDark,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: () =>
                          profileProvider.loadProfile(forceRefresh: true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.dashboardPink,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        localizations.translate(
                              'socialProfessionalProfileInviteRetry',
                            ) ??
                            'Try again',
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildContent({
    required BuildContext context,
    required AppLocalizations localizations,
    required ProfileProvider profileProvider,
    required UserProfile? userProfile,
    required String name,
    String? firstName,
    String? lastName,
    required String? bio,
    required String? persona,
    required String editLabel,
    required String shareLabel,
    required bool hasProfileImage,
    required String profileImagePath,
  }) {
    final postCount = userProfile?.postCount ?? _posts.length;
    final followersCount = userProfile?.followersCount ?? 0;
    final followingCount = userProfile?.followingCount ?? 0;
    final likeCount = userProfile?.likeCount ?? 0;

    final stats = [
      _ProfileStatData(value: '$postCount', label: 'Posts'),
      _ProfileStatData(value: '$likeCount', label: 'Liked'),
      _ProfileStatData(
        value: '$followersCount',
        label: 'Followers',
        onTap: userProfile == null
            ? null
            : () => context.push(
                AppRoutes.socialConnections,
                extra: {
                  'userMongoId': userProfile.id,
                  'followersCount': followersCount,
                  'followingCount': followingCount,
                  'initialTab': 1,
                },
              ),
      ),
      _ProfileStatData(
        value: '$followingCount',
        label: 'Following',
        onTap: userProfile == null
            ? null
            : () => context.push(
                AppRoutes.socialConnections,
                extra: {
                  'userMongoId': userProfile.id,
                  'followersCount': followersCount,
                  'followingCount': followingCount,
                  'initialTab': 0,
                },
              ),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          SafeArea(
            child: NestedScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ProfileQuickActions(
                            isInfluencer: userProfile?.influencer != null,
                            profileName: name,
                            name: name,
                            bio: bio,
                            onRefreshTap: () => _refreshProfile(),
                          ),
                          SizedBox(height: 18.h),
                          Divider(
                            height: 1.h,
                            thickness: 1,
                            color: Colors.white.withOpacity(0.16),
                          ),
                          SizedBox(height: 18.h),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: _ProfileOverviewSection(
                              profileImagePath: hasProfileImage
                                  ? profileImagePath
                                  : null,
                              firstName: firstName,
                              lastName: lastName,
                              name: name,
                              bio: bio,
                              persona: persona,
                              editLabel: editLabel,
                              shareLabel: shareLabel,
                              onEditTap: () async {
                                await context.push(AppRoutes.socialProfileEdit);
                                Future.delayed(
                                  const Duration(seconds: 2),
                                  () => profileProvider.loadProfile(
                                    forceRefresh: true,
                                  ),
                                );
                              },
                              onShareTap: () {
                                final shareText =
                                    'Check out $name${bio != null ? '\n$bio' : ''}';
                                Share.share(shareText);
                              },
                              isInfluencer: userProfile?.influencer != null,
                              profileProvider: profileProvider,
                              onSwitchProfilesTap: () =>
                                  _showProfileSwitcher(profileProvider),
                            ),
                          ),
                          SizedBox(height: 24.h),
                          _ProfileStatsRow(stats: stats),
                          SizedBox(height: 24.h),
                          _CreatorProgressCard(
                            followersCount: followersCount,
                            onTap: () async {
                              await context.push(AppRoutes.socialBecomeCreator);
                              profileProvider.loadProfile(forceRefresh: true);
                            },
                          ),
                          SizedBox(height: 24.h),
                          const _ProfileActionsRow(),
                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
                  ),
                  SliverOverlapAbsorber(
                    handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                      context,
                    ),
                    sliver: SliverPersistentHeader(
                      pinned: true,
                      delegate: _ProfileStickyHeaderDelegate(
                        tabController: _tabController,
                      ),
                    ),
                  ),
                ];
              },
              body: TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_all'),
                    slivers: ProfileGalleryGrid(
                      posts: _posts,
                      isLoading: _isLoadingPosts && _posts.isEmpty,
                      error: _postsError,
                      onRetry: _loadPosts,
                      onPostTap: (post, index) =>
                          _navigateToSinglePost(context, post, index, _posts),
                    ).buildSlivers(context),
                  ),
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_videos'),
                    slivers: ProfileGalleryGrid(
                      posts: _videoPosts,
                      isLoading: _isLoadingPosts && _posts.isEmpty,
                      error: _postsError,
                      onRetry: _loadPosts,
                      onPostTap: (post, index) => _navigateToSinglePost(
                        context,
                        post,
                        index,
                        _videoPosts,
                      ),
                    ).buildSlivers(context),
                  ),
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_images'),
                    slivers: ProfileGalleryGrid(
                      posts: _imagePosts,
                      isLoading: _isLoadingPosts && _posts.isEmpty,
                      error: _postsError,
                      onRetry: _loadPosts,
                      onPostTap: (post, index) => _navigateToSinglePost(
                        context,
                        post,
                        index,
                        _imagePosts,
                      ),
                    ).buildSlivers(context),
                  ),
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_audio'),
                    slivers: ProfileGalleryGrid(
                      posts: _audioPosts,
                      isLoading: _isLoadingPosts && _posts.isEmpty,
                      error: _postsError,
                      onRetry: _loadPosts,
                      onPostTap: (post, index) => _navigateToSinglePost(
                        context,
                        post,
                        index,
                        _audioPosts,
                      ),
                    ).buildSlivers(context),
                  ),
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_live'),
                    slivers: RoomGrid(
                      rooms: _rooms,
                      isLoading: _isLoadingRooms && _rooms.isEmpty,
                      error: _roomsError,
                      onRetry: () => _loadRooms(showLoading: _rooms.isEmpty),
                    ).buildSlivers(context),
                  ),
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_saved'),
                    slivers: ProfileGalleryGrid(
                      posts: _savedReels,
                      isLoading: _isLoadingSavedReels && _savedReels.isEmpty,
                      error: _savedReelsError,
                      onRetry: _loadSavedReels,
                      onPostTap: (post, index) => _navigateToSinglePost(
                        context,
                        post,
                        index,
                        _savedReels,
                      ),
                    ).buildSlivers(context),
                  ),
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_drafts'),
                    slivers: DraftGalleryGrid(
                      drafts: _drafts,
                      isLoading: _isLoadingDrafts && _drafts.isEmpty,
                      error: _draftsError,
                      onRetry: _loadDrafts,
                      onDraftTap: (draft) =>
                          _showDraftOptionsBottomSheet(context, draft),
                    ).buildSlivers(context),
                  ),
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_reposts'),
                    slivers: ProfileGalleryGrid(
                      posts: _privatePosts,
                      isLoading: _isLoadingPosts && _posts.isEmpty,
                      error: _postsError,
                      onRetry: _loadPosts,
                      onPostTap: (post, index) => _navigateToSinglePost(
                        context,
                        post,
                        index,
                        _privatePosts,
                      ),
                    ).buildSlivers(context),
                  ),
                ],
              ),
            ),
          ),
          if (_isDeletingPost)
            Container(
              color: Colors.black54,
              child: const Center(child: ThemedLoader()),
            ),
        ],
      ),
    );
  }

  Widget _buildNestedTabScrollView({
    required Key key,
    required List<Widget> slivers,
  }) {
    return Builder(
      builder: (context) {
        final tabSlivers = <Widget>[
          SliverOverlapInjector(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
          ),
          ...slivers,
        ];
        if (widget.showBottomNav) {
          tabSlivers.add(SliverToBoxAdapter(child: SizedBox(height: 88.h)));
        }
        return RefreshIndicator(
          onRefresh: _refreshProfile,
          color: AppColors.dashboardPink,
          backgroundColor: Colors.black,
          child: CustomScrollView(
            key: key,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: tabSlivers,
          ),
        );
      },
    );
  }

  Future<void> _showProfileSwitcher(ProfileProvider profileProvider) async {
    if (profileProvider.profilePages.isEmpty &&
        !profileProvider.isLoadingProfilePages) {
      unawaited(profileProvider.loadProfilePages());
    }

    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (_) => ChangeNotifierProvider.value(
        value: profileProvider,
        child: _ProfileSwitcherBottomSheet(
          onProfileSelected: () {
            _onProfileSessionChanged();
            loadPageData();
          },
          onAccountCenterTap: () =>
              context.push(AppRoutes.socialAccountSettings),
        ),
      ),
    );
  }
}

// ===========================================================================
// Header widgets
// ===========================================================================

class _CreatorProgressCard extends StatelessWidget {
  const _CreatorProgressCard({required this.followersCount, this.onTap});
  final int followersCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final double progress = (followersCount / 500).clamp(0.0, 1.0);
    final int percentage = (progress * 100).toInt();

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
            decoration: BoxDecoration(
              color: const Color(0xFF092351),
              borderRadius: BorderRadius.circular(28.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, color: Colors.white, size: 18.w),
                SizedBox(width: 10.w),
                Flexible(
                  child: Text(
                    'Gain 500 followers to become a creator.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Stack(
            children: [
              Container(
                height: 8.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF202020),
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    height: 8.h,
                    width: constraints.maxWidth * progress,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6366F1), Color(0xFFEC4899)],
                      ),
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                  );
                },
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  style: TextStyle(color: Colors.white, fontSize: 14.sp),
                  children: [
                    TextSpan(
                      text: '$followersCount/500',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ' followers'),
                  ],
                ),
              ),
              Text(
                '$percentage% complete',
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileActionsRow extends StatelessWidget {
  const _ProfileActionsRow();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SmallGradientPillButton(
                label: 'Creator studio',
                icon: Icons.person_outline,
                backgroundColor: const Color(0xFFFF2D7A),
                onTap: () => context.push(AppRoutes.allneedaStudio),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: _SmallGradientPillButton(
                label: 'Business Hub',
                icon: Icons.campaign_outlined,
                isOutlined: true,
                onTap: () => context.push(AppRoutes.allneedaMarketingHub),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        _WideGradientButton(
          label: 'Creator studio',
          icon: Icons.handshake_outlined,
          gradient: const LinearGradient(
            colors: [Color(0xFF064E3B), Color(0xFF065F46)],
          ),
          onTap: () {},
        ),
      ],
    );
  }
}

class _WideGradientButton extends StatelessWidget {
  const _WideGradientButton({
    required this.label,
    required this.icon,
    required this.gradient,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final Gradient gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20.w, color: Colors.white),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallGradientPillButton extends StatelessWidget {
  const _SmallGradientPillButton({
    required this.label,
    required this.icon,
    this.backgroundColor,
    this.isOutlined = false,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final Color? backgroundColor;
  final bool isOutlined;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: isOutlined ? Colors.transparent : backgroundColor,
          borderRadius: BorderRadius.circular(12.r),
          border: isOutlined
              ? Border.all(color: Colors.white.withOpacity(0.2))
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20.w, color: Colors.white),
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileQuickActions extends StatelessWidget {
  const _ProfileQuickActions({
    required this.isInfluencer,
    required this.profileName,
    this.name,
    this.bio,
    this.onRefreshTap,
  });

  final bool isInfluencer;
  final String profileName;
  final String? name;
  final String? bio;
  final VoidCallback? onRefreshTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _RoundIconButton(
            imagePath: 'assets/icons/social/ic_earning_summery.webp',
            onTap: () => context.push(AppRoutes.socialInsightAnalytics),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _RoundIconButton(
            imagePath: 'assets/icons/social/ic_wallet.webp',
            // onTap: () => context.push(AppRoutes.socialEarningsSummary),
            onTap: () => context.push(AppRoutes.walletPage),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _RoundIconButton(
            imagePath: 'assets/icons/social/share_icon_profile.webp',
            onTap: () {
              final shareText =
                  'Check out ${profileName.isNotEmpty ? profileName : 'my profile'} on Mr Amani!'
                  '${bio != null && bio!.isNotEmpty ? '\n\n$bio' : ''}';

              context.push(
                AppRoutes.socialInviteRefer,
                extra: {
                  'shareText': shareText,
                  'title': profileName.isNotEmpty
                      ? profileName
                      : 'Social Profile',
                },
              );
            },
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _RoundIconButton(
            imagePath: 'assets/icons/social/ic_connect.webp',
            onTap: () => context.push(AppRoutes.socialConnectPage),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _RoundIconButton(
            imagePath: 'assets/icons/social/ic_qr.webp',
            onTap: () => SocialQrCodeDialog.show(context),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _RoundIconButton(
            imagePath: 'assets/icons/social/ic_setting.webp',
            onTap: () => context.push(AppRoutes.socialProfileSettings),
          ),
        ),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({this.icon, this.imagePath, this.svgPath, this.onTap})
    : assert(icon != null || imagePath != null || svgPath != null);

  final IconData? icon;
  final String? imagePath;
  final String? svgPath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50.w,
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Center(
          child: icon != null
              ? Icon(icon, color: Colors.white, size: 24.w)
              : svgPath != null
              ? SvgPicture.asset(
                  svgPath!,
                  width: 24.w,
                  height: 24.w,
                  fit: BoxFit.contain,
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                )
              : Image.asset(
                  imagePath!,
                  width: 24.w,
                  height: 24.w,
                  fit: BoxFit.contain,
                ),
        ),
      ),
    );
  }
}

class _ProfileOverviewSection extends StatelessWidget {
  const _ProfileOverviewSection({
    this.profileImagePath,
    this.firstName,
    this.lastName,
    required this.name,
    this.bio,
    this.persona,
    required this.editLabel,
    required this.shareLabel,
    this.onEditTap,
    this.onShareTap,
    this.onSwitchProfilesTap,
    this.isInfluencer = false,
    required this.profileProvider,
  });

  final String? profileImagePath;
  final String? firstName;
  final String? lastName;
  final String name;
  final String? bio;
  final String? persona;
  final String editLabel;
  final String shareLabel;
  final VoidCallback? onEditTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onSwitchProfilesTap;
  final bool isInfluencer;
  final ProfileProvider profileProvider;

  @override
  Widget build(BuildContext context) {
    final handle =
        '@${(firstName ?? '').toLowerCase()}${(lastName ?? '').toLowerCase()}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {
                if (profileImagePath != null &&
                    profileImagePath!.isNotEmpty &&
                    profileImagePath!.startsWith('http')) {
                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      opaque: false,
                      pageBuilder: (_, __, ___) => FullImageView(
                        imageUrl: profileImagePath!,
                        firstName: firstName,
                        lastName: lastName,
                      ),
                    ),
                  );
                }
              },
              child: UserInitialsAvatar(
                firstName: firstName,
                lastName: lastName,
                size: 72.w,
                imageUrl: profileImagePath,
                heroTag:
                    profileImagePath != null &&
                        profileImagePath!.startsWith('http')
                    ? profileImagePath
                    : null,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 6.0),
                    child: Text(
                      name,
                      style: AppTypography.h3.copyWith(
                        fontSize: 18.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 6.0),
                    child: Text(
                      handle,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 14.sp,
                        color: const Color(0xFF9E9E9E),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Image.asset(
                        'assets/icons/social/platinum_badge.webp',
                        width: 36.w,
                        height: 32.w,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Platinum',
                        style: TextStyle(
                          color: const Color(0xFF7984DF),
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSwitchProfilesTap,
              child: Container(
                width: 36.w,
                height: 36.w,
                decoration: const BoxDecoration(
                  color: Color(0xFF111111),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  color: Colors.white,
                  size: 22.w,
                ),
              ),
            ),
          ],
        ),
        if (bio != null && bio!.isNotEmpty) ...[
          SizedBox(height: 16.h),
          _ExpandableBio(bio: bio),
        ],
      ],
    );
  }
}

class _ProfileSwitcherBottomSheet extends StatelessWidget {
  const _ProfileSwitcherBottomSheet({
    required this.onProfileSelected,
    required this.onAccountCenterTap,
  });

  final VoidCallback onProfileSelected;
  final VoidCallback onAccountCenterTap;

  String _handleFor(String name) {
    final normalized = name.trim().toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]+'),
      '',
    );
    return '@${normalized.isEmpty ? 'profile' : normalized}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, _) {
        final user = profileProvider.userProfile;
        final availableProfiles = profileProvider.getAvailableProfiles();
        final profiles = <ProfileData>[];

        if (availableProfiles.isEmpty && user != null) {
          final personalName =
              '${user.firstName.trim()} ${user.lastName.trim()}'.trim();
          profiles.add(
            ProfileData(
              name: personalName.isEmpty ? 'User' : personalName,
              avatarPath: user.userImage ?? '',
            ),
          );
        }

        profiles.addAll(availableProfiles);

        if (profiles.isEmpty) {
          profiles.add(
            ProfileData(
              name: profileProvider.profileName.isEmpty
                  ? 'User'
                  : profileProvider.profileName,
              avatarPath: profileProvider.profileImagePath,
              profilePageId: profileProvider.selectedProfilePageId,
            ),
          );
        }

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.58,
          ),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.vertical(top: Radius.circular(34.r)),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 14.h),
              Container(
                width: 78.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF242424),
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(24.w, 24.h, 16.w, 22.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Switch profiles',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: Colors.white, size: 26.w),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: Colors.white.withValues(alpha: 0.13),
              ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.fromLTRB(24.w, 22.h, 24.w, 18.h),
                  itemCount: profiles.length,
                  separatorBuilder: (_, __) => SizedBox(height: 14.h),
                  itemBuilder: (context, index) {
                    final profile = profiles[index];
                    return _ProfileSwitcherRow(
                      profile: profile,
                      handle: _handleFor(profile.name),
                      onTap: () async {
                        await profileProvider.setSelectedProfile(
                          name: profile.name,
                          imagePath: profile.avatarPath,
                          profilePageId: profile.profilePageId,
                        );
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                        onProfileSelected();
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 28.h),
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                    onAccountCenterTap();
                  },
                  child: Container(
                    height: 60.h,
                    padding: EdgeInsets.symmetric(horizontal: 18.w),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF5A0828), Color(0xFF150008)],
                      ),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: const Color(0xFFFF2D7A).withValues(alpha: 0.32),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.person, color: Colors.white, size: 24.w),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            'Account center',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17.sp,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 25.w,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileSwitcherRow extends StatelessWidget {
  const _ProfileSwitcherRow({
    required this.profile,
    required this.handle,
    required this.onTap,
  });

  final ProfileData profile;
  final String handle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nameParts = profile.name.trim().split(RegExp(r'\s+'));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          UserInitialsAvatar(
            firstName: nameParts.isEmpty ? '' : nameParts.first,
            lastName: nameParts.length > 1
                ? nameParts.sublist(1).join(' ')
                : '',
            size: 56.w,
            imageUrl: profile.avatarPath,
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  handle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF9E9E9E),
                    fontSize: 15.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandableBio extends StatefulWidget {
  const _ExpandableBio({this.bio});

  final String? bio;

  @override
  State<_ExpandableBio> createState() => _ExpandableBioState();
}

class _ExpandableBioState extends State<_ExpandableBio> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bio = widget.bio?.trim() ?? '';
    if (bio.isEmpty) return const SizedBox();

    final style = AppTypography.bodySmall.copyWith(
      fontSize: 12.sp,
      color: const Color(0xFF696969),
      height: 1.4,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;

        final textPainter = TextPainter(
          text: TextSpan(text: bio, style: style),
          maxLines: 2,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: maxWidth);

        final isOverflowing = textPainter.didExceedMaxLines;

        var visibleText = bio;

        if (!isExpanded && isOverflowing) {
          const moreText = '... more';
          var endIndex = bio.length;

          for (var i = bio.length; i > 0; i--) {
            final testText = bio.substring(0, i) + moreText;
            final tp = TextPainter(
              text: TextSpan(text: testText, style: style),
              maxLines: 2,
              textDirection: TextDirection.ltr,
            )..layout(maxWidth: maxWidth);

            if (!tp.didExceedMaxLines) {
              endIndex = i;
              break;
            }
          }

          visibleText = bio.substring(0, endIndex);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 6.h),
            GestureDetector(
              onTap: () {
                if (isOverflowing) {
                  setState(() => isExpanded = !isExpanded);
                }
              },
              child: RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: style,
                  children: [
                    TextSpan(
                      text: isExpanded
                          ? bio
                          : (isOverflowing ? visibleText : bio),
                    ),
                    if (!isExpanded && isOverflowing)
                      TextSpan(
                        text: '... more',
                        style: style.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (isExpanded && isOverflowing)
                      TextSpan(
                        text: ' less',
                        style: style.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                maxLines: isExpanded ? null : 2,
                overflow: TextOverflow.clip,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProfileStatsRow extends StatelessWidget {
  const _ProfileStatsRow({required this.stats});

  final List<_ProfileStatData> stats;

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (var index = 0; index < stats.length; index++) ...[
          Expanded(child: _StatTile(stat: stats[index])),
          if (index < stats.length - 1)
            Container(
              width: 1.w,
              height: 32.h,
              color: Colors.white.withOpacity(0.1),
            ),
        ],
      ],
    );
  }
}

class _ProfileStatData {
  const _ProfileStatData({
    required this.value,
    required this.label,
    this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback? onTap;
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final _ProfileStatData stat;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: stat.onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            stat.value,
            style: AppTypography.h2.copyWith(
              fontSize: 18.sp,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            stat.label,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 12.sp,
              color: const Color(0xFF9E9E9E),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sticky tab-bar header for the profile's NestedScrollView.
///
/// Uses an [AnimatedBuilder] on the [TabController]'s animation so the tab
/// bar repaints (selected label/indicator) as the user switches tabs.
/// Relying on `shouldRebuild` diffing two delegates doesn't work here because
/// both delegates share the same underlying TabController instance, so an
/// index comparison between "old" and "new" delegates is always comparing a
/// controller against itself.
class _ProfileStickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  _ProfileStickyHeaderDelegate({required this.tabController});

  final TabController tabController;

  static final double _headerHeight = 48.h;

  @override
  double get minExtent => _headerHeight;

  @override
  double get maxExtent => _headerHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return AnimatedBuilder(
      animation: tabController.animation ?? tabController,
      builder: (context, _) {
        return SizedBox.expand(
          child: ColoredBox(
            color: Colors.black,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _ProfileTabBar(controller: tabController),
            ),
          ),
        );
      },
    );
  }

  @override
  bool shouldRebuild(covariant _ProfileStickyHeaderDelegate oldDelegate) {
    return oldDelegate.tabController != tabController;
  }
}

class _ProfileTabBar extends StatelessWidget {
  const _ProfileTabBar({required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      padding: EdgeInsets.zero,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(width: 2.w, color: Colors.white),
        insets: EdgeInsets.symmetric(horizontal: 16.w),
      ),
      labelColor: Colors.white,
      unselectedLabelColor: const Color(0xFF9E9E9E),
      labelStyle: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w400,
      ),
      dividerColor: Colors.transparent,
      tabs: const [
        Tab(text: 'Posts'),
        Tab(text: 'Videos'),
        Tab(text: 'Images'),
        Tab(text: 'Audio'),
        Tab(text: 'LIVE'),
        Tab(text: 'Saved'),
        Tab(text: 'Draft'),
        Tab(text: 'Re-posts'),
      ],
    );
  }
}

// ===========================================================================
// Grid data holders (not widgets — used only for their buildSlivers() method)
// ===========================================================================

/// Builds the sliver list for a grid of [ReelModel] posts (loading / error /
/// empty / populated states). This is a plain helper class, not a Widget —
/// only `buildSlivers()` is used, so there is exactly one rendering path.
class ProfileGalleryGrid {
  ProfileGalleryGrid({
    required this.posts,
    this.isLoading = false,
    this.error,
    this.onRetry,
    this.onPostTap,
    this.showFullCaption = false,
  });

  final List<ReelModel> posts;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;
  final void Function(ReelModel post, int index)? onPostTap;
  final bool showFullCaption;

  SliverGridDelegate get _gridDelegate =>
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8.h,
        crossAxisSpacing: 8.w,
        childAspectRatio: 0.68,
      );

  Widget _buildGalleryItem(BuildContext context, int index) {
    final post = posts[index];
    String? imageUrl = post.coverImage.isNotEmpty
        ? post.coverImage
        : (post.image.isNotEmpty ? post.image.first : null);

    final isAudioPost = AudioPostUtils.isReelAudioPost(
      songImage: post.songImage,
      postType: post.postType,
      songs: post.songs,
      videoUrls: post.videoUrl,
      imageUrls: post.image,
    );

    var isVideoUrl = false;
    String? videoUrlForThumbnail;

    if (!isAudioPost && post.videoUrl.isNotEmpty) {
      final hasImage = post.image.isNotEmpty && post.image.first.isNotEmpty;
      final hasCover =
          post.coverImage.isNotEmpty && !_isVideoUrl(post.coverImage);

      if (hasCover) {
        imageUrl = post.coverImage;
      } else if (hasImage) {
        imageUrl = post.image.first;
      } else {
        isVideoUrl = true;
        videoUrlForThumbnail = post.videoUrl.first;
        imageUrl = null;
      }
    }

    return _GalleryTile(
      imageUrl: imageUrl,
      videoUrl: videoUrlForThumbnail,
      isVideoThumbnail: isVideoUrl,
      isAudioPost: isAudioPost,
      post: post,
      onTap: onPostTap != null ? () => onPostTap!(post, index) : null,
      showFullCaption: showFullCaption,
    );
  }

  List<Widget> buildSlivers(BuildContext context) {
    if (isLoading) {
      return [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (_, __) => const _ShimmerGridTile(),
              childCount: 9,
            ),
            gridDelegate: _gridDelegate,
          ),
        ),
      ];
    }

    if (error != null) {
      return [_buildErrorSliver(error!, onRetry)];
    }

    if (posts.isEmpty) {
      return [_buildEmptySliver('No posts yet')];
    }

    return [
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildGalleryItem(context, index),
            childCount: posts.length,
          ),
          gridDelegate: _gridDelegate,
        ),
      ),
    ];
  }
}

/// Builds the sliver list for the "LIVE" rooms grid.
class RoomGrid {
  RoomGrid({
    required this.rooms,
    this.isLoading = false,
    this.error,
    this.onRetry,
  });

  final List<RoomModel> rooms;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;

  SliverGridDelegate get _gridDelegate =>
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8.h,
        crossAxisSpacing: 8.w,
        childAspectRatio: 0.68,
      );

  List<Widget> buildSlivers(BuildContext context) {
    if (isLoading) {
      return [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (_, __) => const _ShimmerGridTile(),
              childCount: 9,
            ),
            gridDelegate: _gridDelegate,
          ),
        ),
      ];
    }

    if (error != null) {
      return [_buildErrorSliver(error!, onRetry)];
    }

    if (rooms.isEmpty) {
      return [_buildEmptySliver('No Live yet')];
    }

    return [
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (_, index) => _RoomCard(room: rooms[index]),
            childCount: rooms.length,
          ),
          gridDelegate: _gridDelegate,
        ),
      ),
    ];
  }
}

/// Builds the sliver list for the drafts grid.
class DraftGalleryGrid {
  DraftGalleryGrid({
    required this.drafts,
    this.isLoading = false,
    this.error,
    this.onRetry,
    this.onDraftTap,
  });

  final List<ReelDraftModel> drafts;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;
  final void Function(ReelDraftModel)? onDraftTap;

  SliverGridDelegate get _gridDelegate =>
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 8.h,
        crossAxisSpacing: 8.w,
        childAspectRatio: 0.68,
      );

  Widget _buildDraftItem(BuildContext context, int index) {
    final draft = drafts[index];
    String? imageUrl = draft.coverImage.isNotEmpty
        ? draft.coverImage
        : (draft.image.isNotEmpty ? draft.image.first : null);

    var isVideoUrl = false;
    String? videoUrlForThumbnail;

    if (imageUrl != null &&
        _isVideoUrl(imageUrl) &&
        draft.videoUrl.isNotEmpty) {
      isVideoUrl = true;
      videoUrlForThumbnail = draft.videoUrl.first;
      imageUrl = null;
    }

    return _GalleryTile(
      imageUrl: imageUrl,
      videoUrl: videoUrlForThumbnail,
      isVideoThumbnail: isVideoUrl,
      post: draft.toPreviewReelModel(),
      onTap: onDraftTap != null ? () => onDraftTap!(draft) : null,
    );
  }

  List<Widget> buildSlivers(BuildContext context) {
    if (isLoading) {
      return [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (_, __) => const _ShimmerGridTile(),
              childCount: 9,
            ),
            gridDelegate: _gridDelegate,
          ),
        ),
      ];
    }

    if (error != null) {
      return [_buildErrorSliver(error!, onRetry)];
    }

    if (drafts.isEmpty) {
      return [_buildEmptySliver('No drafts yet')];
    }

    return [
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildDraftItem(context, index),
            childCount: drafts.length,
          ),
          gridDelegate: _gridDelegate,
        ),
      ),
    ];
  }
}

/// Shared "error with retry" sliver used by all three grid helpers above.
Widget _buildErrorSliver(String message, VoidCallback? onRetry) {
  return SliverFillRemaining(
    hasScrollBody: false,
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white.withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            SizedBox(height: 12.h),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.dashboardPink,
              ),
              child: const Text('Retry'),
            ),
          ],
        ],
      ),
    ),
  );
}

/// Shared "empty state" sliver used by all three grid helpers above.
Widget _buildEmptySliver(String message) {
  return SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.only(top: 40.h),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white.withOpacity(0.6)),
      ),
    ),
  );
}

// ===========================================================================
// Tiles
// ===========================================================================

class _GalleryTile extends StatelessWidget {
  const _GalleryTile({
    this.imageUrl,
    this.videoUrl,
    this.isVideoThumbnail = false,
    this.isAudioPost = false,
    required this.post,
    this.onTap,
    this.showFullCaption = false,
  });

  final String? imageUrl;
  final String? videoUrl;
  final bool isVideoThumbnail;
  final bool isAudioPost;
  final ReelModel post;
  final VoidCallback? onTap;
  final bool showFullCaption;

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }

  Widget _buildAudioGalleryTile({required ReelModel post}) {
    final coverUrl = AudioPostUtils.resolveAudioCoverImageUrl(
      coverImage: post.coverImage,
      imageUrls: post.image,
    );
    final bgColor = AudioPostUtils.parseBackgroundColor(post.songImage);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (coverUrl != null)
          Image.network(
            coverUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => ColoredBox(color: bgColor),
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return ColoredBox(color: bgColor);
            },
          )
        else
          ColoredBox(color: bgColor),
        Center(
          child: Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.mic_rounded, size: 32.sp, color: Colors.white),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasVideo = post.videoUrl.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      onLongPress: () => _showPostOptions(context, post),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          color: const Color(0xFF1A1A1A),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (isAudioPost)
                _buildAudioGalleryTile(post: post)
              else if (isVideoThumbnail && videoUrl != null)
                VideoThumbnailWidget(
                  videoUrl: videoUrl!,
                  fit: BoxFit.cover,
                  placeholder: const ShimmerPlaceholder(),
                  errorWidget: Container(
                    color: Colors.grey.withOpacity(0.1),
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.white.withOpacity(0.2),
                      size: 24.w,
                    ),
                  ),
                )
              else if (imageUrl != null)
                Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey.withOpacity(0.1),
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.white.withOpacity(0.2),
                      size: 24.w,
                    ),
                  ),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const ShimmerPlaceholder();
                  },
                )
              else
                Container(
                  color: Colors.grey.withOpacity(0.1),
                  child: Icon(
                    Icons.image,
                    color: Colors.white.withOpacity(0.2),
                    size: 24.w,
                  ),
                ),
              if (hasVideo)
                Center(
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 32.w,
                  ),
                ),
              Positioned(
                left: 10.w,
                bottom: 10.h,
                child: Row(
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      color: Colors.white,
                      size: 14.w,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      _formatCount(post.viewCount ?? 0),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (post.pinVideo == true)
                Positioned(
                  top: 8.h,
                  left: 8.w,
                  child: Icon(Icons.push_pin, size: 16.w, color: Colors.white),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPostOptions(BuildContext context, ReelModel post) {
    final provider = context.read<SocialReelProvider>();

    final currentPost = provider.reels.firstWhere(
      (p) => p.realPostId == post.realPostId,
      orElse: () => post,
    );

    final isPinned = currentPost.pinVideo ?? false;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.push_pin, color: Colors.white),
                title: Text(
                  isPinned ? 'Unpin from profile' : 'Pin to profile',
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () async {
                  Navigator.pop(context);

                  if (post.realPostId == null) {
                    AppSnackbar.showError('Invalid post ID');
                    return;
                  }

                  final success = await provider.togglePinReel(
                    post.realPostId!,
                  );

                  if (success && context.mounted) {
                    Future.microtask(() {
                      if (!context.mounted) return;
                      context
                          .findAncestorStateOfType<_SocialProfilePageState>()
                          ?._refreshPostsIncremental();
                    });
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room});

  final RoomModel room;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: Stack(
        children: [
          Positioned.fill(child: Container(color: Colors.white)),
          Positioned.fill(
            child: room.coverImage.isNotEmpty
                ? Image.network(
                    room.coverImage,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.withOpacity(0.3),
                        child: Icon(
                          Icons.broken_image,
                          color: Colors.white.withOpacity(0.5),
                          size: 24.w,
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const ShimmerPlaceholder();
                    },
                  )
                : Container(
                    color: Colors.grey.withOpacity(0.3),
                    child: Icon(
                      Icons.image,
                      color: Colors.white.withOpacity(0.5),
                      size: 24.w,
                    ),
                  ),
          ),
          Positioned(
            left: 5.w,
            bottom: 10.h,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (room.roomName.isNotEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 11.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2623),
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: Text(
                      room.roomName,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 10.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                if (room.roomName.isNotEmpty) SizedBox(height: 4.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 11.w,
                    vertical: 3.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2623),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow, size: 14.w, color: Colors.white),
                      if (room.emoji.isNotEmpty) ...[
                        SizedBox(width: 5.w),
                        Text(
                          room.emoji,
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 10.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DraftOptionsBottomSheet extends StatelessWidget {
  const _DraftOptionsBottomSheet({
    required this.draft,
    required this.onOpen,
    required this.onRemove,
  });

  final ReelDraftModel draft;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: EdgeInsets.only(top: 6.5.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: const Color(0xFF9B9B9B),
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          Container(
            margin: EdgeInsets.only(
              top: 15.h,
              left: 10.w,
              right: 10.w,
              bottom: 10.h,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF353536),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(20.r),
                bottom: Radius.circular(20.r),
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 15.h),
            child: Column(
              children: [
                _BottomSheetOption(
                  icon: Icons.open_in_new_outlined,
                  label: localizations.translate('open') ?? 'Open',
                  onTap: onOpen,
                ),
                SizedBox(height: 13.h),
                _BottomSheetOption(
                  icon: Icons.delete_outline,
                  label: localizations.translate('remove') ?? 'Remove',
                  onTap: onRemove,
                  textColor: Colors.red,
                  iconColor: Colors.red,
                ),
                SizedBox(height: 10.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomSheetOption extends StatelessWidget {
  const _BottomSheetOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.textColor,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? textColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final finalTextColor = textColor ?? Colors.white;
    final finalIconColor = iconColor ?? Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 18.w, color: finalIconColor),
          SizedBox(width: 10.w),
          Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 16.sp,
              color: finalTextColor,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class FullImageView extends StatelessWidget {
  const FullImageView({
    super.key,
    required this.imageUrl,
    this.firstName,
    this.lastName,
  });

  final String imageUrl;
  final String? firstName;
  final String? lastName;

  @override
  Widget build(BuildContext context) {
    final name = '${firstName ?? ''} ${lastName ?? ''}'.trim();

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.95),
      body: Stack(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Center(
              child: Hero(
                tag: imageUrl,
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4,
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShimmerGridTile extends StatelessWidget {
  const _ShimmerGridTile();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade800,
        highlightColor: Colors.grey.shade600,
        child: Container(color: Colors.grey.shade800),
      ),
    );
  }
}

class ShimmerPlaceholder extends StatelessWidget {
  const ShimmerPlaceholder({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
  });

  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(14.r),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade800,
        highlightColor: Colors.grey.shade600,
        child: Container(
          width: width,
          height: height,
          color: Colors.grey.shade800,
        ),
      ),
    );
  }
}
