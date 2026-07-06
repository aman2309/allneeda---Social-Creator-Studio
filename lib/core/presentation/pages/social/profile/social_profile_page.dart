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

  late final TabController _tabController;

  final ScrollController _scrollController = ScrollController();

  int _currentPage = 1;
  int _limit = 20;
  bool _hasMore = true;

  /// Saved template
  List<TemplateModel> _savedTemplates = [];
  bool _isLoadingSavedTemplates = false;
  String? _savedTemplatesError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 8, vsync: this);
    _scrollController.addListener(() {
      final position = _scrollController.position;

      // Early load trigger (approx 60% scroll)
      if (position.pixels >= position.maxScrollExtent * 0.6) {
        loadMorePosts();
      }
    });
    ProfileGridRefreshNotifier.instance.addListener(
      _onProfileGridRefreshRequested,
    );
  }

  void _onProfileGridRefreshRequested() {
    if (!mounted) return;
    if (!_hasInitialized) return;
    _currentPage = 1;
    _hasMore = true;
    refreshIncremental();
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

  @override
  void didUpdateWidget(SocialProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Handle shouldRefresh parameter change (when navigating back from create post/story)
    if (widget.shouldRefresh && !oldWidget.shouldRefresh) {
      refreshIncremental();
    }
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

  /// Called when page becomes visible to load data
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

  /// Called to refresh only incremental changes (used after creating/deleting content)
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

        // Refresh each tab's data incrementally instead of full reload
        _refreshPostsIncremental();
        _refreshSavedReelsIncremental();
        _refreshDraftsIncremental();

      } catch (e) {
        debugPrint('SocialProfilePage.refreshIncremental: Error - $e');
      }
    });
  }

  Future<void> _refreshPostsIncremental() async {
    if (_isLoadingPosts) return;

    debugPrint("🔄 Refreshing posts (page: $_currentPage, limit: $_limit)");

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
          debugPrint("❌ Refresh failed: ${failure.message}");
        },
        (response) {
          final newData = response.data;

          debugPrint("✅ API SUCCESS → ${newData.length} items");

          setState(() {
            // Pagination logic
            if (_currentPage == 1) {
              _posts = newData;
            } else {
              _posts.addAll(newData);
            }

            // Has more check
            _hasMore = newData.length == _limit;

            // Pin sort
            _posts = List.from(_posts)
              ..sort((a, b) {
                final aPin = (a.pinVideo ?? false) ? 1 : 0;
                final bPin = (b.pinVideo ?? false) ? 1 : 0;
                return bPin.compareTo(aPin);
              });
            _persistToCache();
          });
        },
      );
    } catch (e) {
      debugPrint("❌ Exception: $e");
    }
  }

  Future<void> loadMorePosts() async {
    if (!_hasMore || _isLoadingPosts) return;

    setState(() {
      _isLoadingPosts = true;
    });

    _currentPage++;

    debugPrint("📥 Load more → page $_currentPage");

    await _refreshPostsIncremental();

    setState(() {
      _isLoadingPosts = false;
    });
  }

  /// Refresh rooms incrementally without full reload
  Future<void> _refreshRoomsIncremental() async {
    if (_isLoadingRooms) return; // Don't refresh if already loading

    debugPrint(
      'SocialProfilePage._refreshRoomsIncremental: Refreshing rooms incrementally',
    );

    try {
      final params = const GetRoomsByAuthParams(
        page: 1,
        limit: 10,
        status: true,
        sortBy: 'created_at',
        sortOrder: 'desc',
      );

      final result = await _getRoomsByAuth(params);

      if (mounted) {
        result.fold(
          (failure) {
            // On failure, don't update UI - keep existing data
            debugPrint(
              'SocialProfilePage._refreshRoomsIncremental: Failed to refresh rooms - $failure',
            );
          },
          (response) {
            setState(() {
              _rooms = response.data;
            });
            debugPrint(
              'SocialProfilePage._refreshRoomsIncremental: Successfully refreshed ${response.data.length} rooms',
            );
          },
        );
      }
    } catch (e) {
      debugPrint('SocialProfilePage._refreshRoomsIncremental: Exception - $e');
    }
  }

  /// Refresh saved reels incrementally without full reload
  Future<void> _refreshSavedReelsIncremental() async {
    if (_isLoadingSavedReels) return; // Don't refresh if already loading

    debugPrint(
      'SocialProfilePage._refreshSavedReelsIncremental: Refreshing saved reels incrementally',
    );

    try {
      final result = await _reelRepository.getSavedReelsByAuth();

      if (mounted) {
        result.fold(
          (failure) {
            // On failure, don't update UI - keep existing data
            debugPrint(
              'SocialProfilePage._refreshSavedReelsIncremental: Failed to refresh saved reels - $failure',
            );
          },
          (response) {
            setState(() {
              _savedReels = response.data;
            });
            debugPrint(
              'SocialProfilePage._refreshSavedReelsIncremental: Successfully refreshed ${response.data.length} saved reels',
            );
          },
        );
      }
    } catch (e) {
      debugPrint(
        'SocialProfilePage._refreshSavedReelsIncremental: Exception - $e',
      );
    }
  }

  /// Refresh drafts incrementally without full reload
  Future<void> _refreshDraftsIncremental() async {
    if (_isLoadingDrafts) return; // Don't refresh if already loading

    debugPrint(
      'SocialProfilePage._refreshDraftsIncremental: Refreshing drafts incrementally',
    );

    try {
      final params = const GetReelDraftsByAuthParams(page: 1, limit: 50);

      final result = await _getReelDraftsByAuth(params);

      if (mounted) {
        result.fold(
          (failure) {
            // On failure, don't update UI - keep existing data
            debugPrint(
              'SocialProfilePage._refreshDraftsIncremental: Failed to refresh drafts - $failure',
            );
          },
          (response) {
            setState(() {
              _drafts = response.data;
            });
            debugPrint(
              'SocialProfilePage._refreshDraftsIncremental: Successfully refreshed ${response.data.length} drafts',
            );
          },
        );
      }
    } catch (e) {
      debugPrint('SocialProfilePage._refreshDraftsIncremental: Exception - $e');
    }
  }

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

      debugPrint("📡 Calling API → page: $_currentPage, limit: $_limit");

      final result = await _getReelsByAuth(params);

      if (!mounted) return;

      result.fold(
        (failure) {
          debugPrint("❌ API FAILED: ${failure.message}");

          setState(() {
            _isLoadingPosts = false;
            _postsError = _mapFailureToMessage(failure);
          });
        },
        (response) {
          final data = response.data;

          debugPrint("✅ API SUCCESS → ${data.length} posts");

          setState(() {
            _isLoadingPosts = false;

            // Set data
            _posts = List.from(data);

            // Has more check
            _hasMore = data.length == _limit;

            // Pinned posts top
            _posts.sort((a, b) {
              final aPin = (a.pinVideo ?? false) ? 1 : 0;
              final bPin = (b.pinVideo ?? false) ? 1 : 0;
              return bPin.compareTo(aPin);
            });
            _persistToCache();
          });
        },
      );
    } catch (e, stack) {
      debugPrint("Exception in _loadPosts: $e\n$stack");

      if (!mounted) return;

      setState(() {
        _isLoadingPosts = false;
        _postsError = "Something went wrong";
      });
    }
  }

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

    if (mounted) {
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
  }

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

    if (mounted) {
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
  }

  Future<void> _refreshProfile() async {
    if (!mounted) return;

    // Refresh all data: profile, posts, and rooms
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );

    // Refresh profile data
    await profileProvider.loadProfile(forceRefresh: true);

    // Refresh posts, rooms, saved reels, and drafts in parallel
    await Future.wait([
      _loadPosts(),
      _loadSavedReels(),
      _loadSavedTemplates(),
      _loadDrafts(),
    ]);
  }

  String? _mapFailureToMessage(Failure failure) {
    if (failure is ServerFailure) {
      return failure.message;
    } else if (failure is NetworkFailure) {
      return failure.message;
    } else {
      return 'An unexpected error occurred';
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
      _persistToCache();
    });
  }

  void _handleOpenDraft(BuildContext context, ReelDraftModel draft) {
    // Map draft to a temporary ReelModel so we can reuse the existing
    // edit flow in SocialCreatePostPage (it expects ReelModel for postToEdit)
    final postFromDraft = ReelModel(
      id: draft.id ?? '',
      title: draft.title,
      description: draft.description,
      image: draft.image,
      emoji: draft.emoji,
      videoUrl: draft.videoUrl,
      coverImage: draft.coverImage,
      status: draft.status,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    context.push(
      AppRoutes.socialCreatePost,
      extra: {
        'postToEdit': postFromDraft,
        'reelDraftPostId': draft.reelDraftPostId,
      },
    );
  }

  Future<void> _deleteDraft(BuildContext context, ReelDraftModel draft) async {
    final reelDraftPostId = draft.reelDraftPostId;
    if (reelDraftPostId == null) {
      return;
    }

    setState(() {
      _isDeletingPost = true;
    });

    final result = await _deleteReelDraft(reelDraftPostId);

    if (!mounted) return;

    setState(() {
      _isDeletingPost = false;
    });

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
        // Refresh drafts list incrementally after successful delete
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

  @override
  void dispose() {
    ProfileGridRefreshNotifier.instance.removeListener(
      _onProfileGridRefreshRequested,
    );
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, _) {
        final userProfile = profileProvider.userProfile;

        if (userProfile == null) {
          final errorMessage = profileProvider.errorMessage;

          return Scaffold(
            backgroundColor: const Color(0xff111111),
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
                            onPressed: () {
                              profileProvider.loadProfile(forceRefresh: true);
                            },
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

        final first = userProfile.firstName.trim();
        final last = userProfile.lastName.trim();
        final displayName = '$first $last'.trim();

        /// EXTRA DATA
        final String? bio = userProfile.bio;
        final String? persona = userProfile.personType;

        /// LOCALIZED LABELS
        final editLabel =
            localizations.translate('socialProfileEdit') ?? 'Edit';

        final shareLabel =
            localizations.translate('socialProfileShare') ?? 'Share & Earn';

        /// PROFILE IMAGE CHECK
        final profileImagePath = profileProvider.profileImagePath;
        final bool hasProfileImage =
            profileImagePath.isNotEmpty && profileImagePath.startsWith('http');

        /// NAME SPLIT SAFE
        var firstName = userProfile.firstName;
        var lastName = userProfile.lastName;

        if (firstName.isEmpty && lastName.isEmpty && displayName.isNotEmpty) {
          final parts = displayName.trim().split(RegExp(r'\s+'));

          firstName = parts.isNotEmpty ? parts.first : '';
          lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
        }

        /// FINAL UI CALL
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

  bool _isAudioPost(ReelModel post) => AudioPostUtils.isReelAudioPost(
    songImage: post.songImage,
    postType: post.postType,
    songs: post.songs,
    videoUrls: post.videoUrl,
    imageUrls: post.image,
  );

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
          backgroundColor: const Color(0xff111111),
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

    final videoPosts = _posts
        .where((p) => p.videoUrl.isNotEmpty && !_isAudioPost(p))
        .toList();
    final imagePosts = _posts
        .where(
          (p) => p.image.isNotEmpty && p.videoUrl.isEmpty && !_isAudioPost(p),
        )
        .toList();
    final audioPosts = _posts.where(_isAudioPost).toList();
    final privatePosts = _posts.where((p) => p.isVisibility == false).toList();
    final stats = [
      _ProfileStatData(value: '$postCount', label: 'Posts'),
      _ProfileStatData(value: '$likeCount', label: 'Liked'),
      _ProfileStatData(value: '$followersCount', label: 'Followers'),
      _ProfileStatData(value: '$followingCount', label: 'Following'),
    ];

    return Scaffold(
      backgroundColor: const Color(0xff111111),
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
                          ),
                          SizedBox(height: 24.h),
                          Container(
                            padding: EdgeInsets.all(20.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1A1A),
                              borderRadius: BorderRadius.circular(32.r),
                            ),
                            child: Column(
                              children: [
                                _ProfileOverviewSection(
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
                                    Future.delayed(const Duration(seconds: 2), () {
                                      profileProvider.loadProfile(forceRefresh: true);
                                    });
                                  },
                                  onShareTap: () {
                                    final shareText =
                                        'Check out $name${bio != null ? '\n$bio' : ''}';
                                    Share.share(shareText);
                                  },
                                  isInfluencer: userProfile?.influencer != null,
                                  profileProvider: profileProvider,
                                ),
                                SizedBox(height: 16.h),
                                _BecomeInfluencerButton(
                                  onTap: () async {
                                    await context.push(
                                      AppRoutes.socialBecomeCreator,
                                    );
                                    profileProvider.loadProfile(forceRefresh: true);
                                  },
                                  followersCount: followersCount,
                                ),
                                SizedBox(height: 20.h),
                                _ProfileStatsRow(stats: stats),
                                SizedBox(height: 20.h),
                                const _AlneedaStudioButton(),
                              ],
                            ),
                          ),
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
                    slivers: _ProfileGalleryGrid(
                      posts: _posts,
                      isLoading: _isLoadingPosts && _posts.isEmpty,
                      error: _postsError,
                      onRetry: _loadPosts,
                      onPostTap: (post, index) => _navigateToSinglePost(
                        context,
                        post,
                        index,
                        _posts,
                      ),
                    ).buildSlivers(context),
                  ),
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_videos'),
                    slivers: _ProfileGalleryGrid(
                      posts: videoPosts,
                      isLoading: _isLoadingPosts && _posts.isEmpty,
                      error: _postsError,
                      onRetry: _loadPosts,
                      onPostTap: (post, index) => _navigateToSinglePost(
                        context,
                        post,
                        index,
                        videoPosts,
                      ),
                    ).buildSlivers(context),
                  ),
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_images'),
                    slivers: _ProfileGalleryGrid(
                      posts: imagePosts,
                      isLoading: _isLoadingPosts && _posts.isEmpty,
                      error: _postsError,
                      onRetry: _loadPosts,
                      onPostTap: (post, index) => _navigateToSinglePost(
                        context,
                        post,
                        index,
                        imagePosts,
                      ),
                    ).buildSlivers(context),
                  ),
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_audio'),
                    slivers: _ProfileGalleryGrid(
                      posts: audioPosts,
                      isLoading: _isLoadingPosts && _posts.isEmpty,
                      error: _postsError,
                      onRetry: _loadPosts,
                      onPostTap: (post, index) => _navigateToSinglePost(
                        context,
                        post,
                        index,
                        audioPosts,
                      ),
                    ).buildSlivers(context),
                  ),
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_live'),
                    slivers: _RoomGrid(
                      rooms: _rooms,
                      isLoading: _isLoadingRooms && _rooms.isEmpty,
                      error: _roomsError,
                    ).buildSlivers(context),
                  ),
                  _buildNestedTabScrollView(
                    key: const PageStorageKey<String>('profile_tab_saved'),
                    slivers: _ProfileGalleryGrid(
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
                    slivers: _DraftGalleryGrid(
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
                    slivers: _ProfileGalleryGrid(
                      posts: privatePosts,
                      isLoading: _isLoadingPosts && _posts.isEmpty,
                      error: _postsError,
                      onRetry: _loadPosts,
                      onPostTap: (post, index) => _navigateToSinglePost(
                        context,
                        post,
                        index,
                        privatePosts,
                      ),
                    ).buildSlivers(context),
                  ),
                ],
              ),
            ),
          ),

          /// LOADING OVERLAY
          if (_isDeletingPost)
            Container(
              color: Colors.black54,
              child: const Center(child: ThemedLoader()),
            ),
        ],
      ),
    );
  }
}

class _BecomeInfluencerButton extends StatelessWidget {
  const _BecomeInfluencerButton({
    required this.onTap,
    required this.followersCount,
  });

  final VoidCallback onTap;
  final int followersCount;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFFF2D7A)),
        ),
        child: Center(
          child: Text(
            "Become an influencer",
            style: TextStyle(
              color: const Color(0xFFFF2D7A),
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _AlneedaStudioButton extends StatelessWidget {
  const _AlneedaStudioButton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SmallGradientPillButton(
            label: 'Alneeda studio',
            icon: Icons.person_outline,
            backgroundColor: const Color(0xFFFF2D7A),
            onTap: () => context.push(AppRoutes.allneedaStudio),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _SmallGradientPillButton(
            label: 'Marketing Hub',
            icon: Icons.campaign_outlined,
            isOutlined: true,
            onTap: () {},
          ),
        ),
      ],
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
  _ProfileQuickActions({
    required this.isInfluencer,
    required this.profileName,
    this.name,
    this.bio,
  });

  final bool isInfluencer;
  final String profileName;
  String? name;
  String? bio;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _RoundIconButton(
            imagePath: 'assets/images/social/wallet.png',
            onTap: () => context.push(AppRoutes.socialEarningsSummary),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _RoundIconButton(
            imagePath: 'assets/icons/social/share.png',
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
            imagePath: 'assets/images/social/stash_link-solid.png',
            onTap: () {
              context.push(AppRoutes.socialConnectPage);
            },
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _RoundIconButton(
            icon: Icons.qr_code_2,
            onTap: () => SocialQrCodeDialog.show(context),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _RoundIconButton(
            icon: Icons.settings_outlined,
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
        height: 52.w,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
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
  final bool isInfluencer;
  final ProfileProvider profileProvider;

  @override
  Widget build(BuildContext context) {
    return Column(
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
            size: 96.w,
            imageUrl: profileImagePath,
            heroTag: profileImagePath != null &&
                    profileImagePath!.startsWith('http')
                ? profileImagePath
                : null,
          ),
        ),
        SizedBox(height: 16.h),
        Text(
          name,
          textAlign: TextAlign.center,
          style: AppTypography.h3.copyWith(
            fontSize: 20.sp,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (persona != null && persona!.isNotEmpty) ...[
          SizedBox(height: 4.h),
          Text(
            persona!,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 14.sp,
              color: const Color(0xFF9E9E9E),
            ),
          ),
        ],
        if (bio != null && bio!.isNotEmpty) _ExpandableBio(bio: bio),
      ],
    );
  }
}

class _ExpandableBio extends StatefulWidget {
  final String? bio;
  const _ExpandableBio({this.bio});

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
        );

        textPainter.layout(maxWidth: maxWidth);

        final isOverflowing = textPainter.didExceedMaxLines;

        String visibleText = bio;

        if (!isExpanded && isOverflowing) {
          int endIndex = bio.length;

          final moreText = "... more";

          for (int i = bio.length; i > 0; i--) {
            final testText = bio.substring(0, i) + moreText;

            final tp = TextPainter(
              text: TextSpan(text: testText, style: style),
              maxLines: 2,
              textDirection: TextDirection.ltr,
            );

            tp.layout(maxWidth: maxWidth);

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
                  setState(() {
                    isExpanded = !isExpanded;
                  });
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
                        text: "... more",
                        style: style.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (isExpanded && isOverflowing)
                      TextSpan(
                        text: " less",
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

class _ProfileMiniButton extends StatelessWidget {
  const _ProfileMiniButton({
    required this.label,
    required this.backgroundColor,
    this.textColor = Colors.white,
    this.onTap,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(100.r),
        ),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              color: textColor,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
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
        for (int index = 0; index < stats.length; index++) ...[
          Expanded(
            child: _StatTile(stat: stats[index]),
          ),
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
  const _ProfileStatData({required this.value, required this.label});

  final String value;
  final String label;
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final _ProfileStatData stat;

  @override
  Widget build(BuildContext context) {
    return Column(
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
    );
  }
}

class _ProfileStickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  _ProfileStickyHeaderDelegate({
    required this.tabController,
  });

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
    return ColoredBox(
      color: const Color(0xff111111),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: _ProfileTabBar(controller: tabController),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _ProfileStickyHeaderDelegate oldDelegate) {
    return oldDelegate.tabController.index != tabController.index;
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
      labelStyle: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
      ),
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

/// Helper function to check if a URL is a video URL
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

class _ProfileGalleryGrid extends StatelessWidget {
  const _ProfileGalleryGrid({
    required this.posts,
    this.isLoading = false,
    this.error,
    this.onRetry,
    this.onPostTap,
    this.showFullCaption = false,
    this.scrollController,
  });

  final List<ReelModel> posts;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;
  final void Function(ReelModel post, int index)? onPostTap;
  final bool showFullCaption;
  final ScrollController? scrollController;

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

    bool isVideoUrl = false;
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
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  error!,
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
        ),
      ];
    }

    if (posts.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 40.h),
            child: Text(
              'No posts yet',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(0.6)),
            ),
          ),
        ),
      ];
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

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return GridView.builder(
        padding: EdgeInsets.zero,
        primary: false,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        controller: null,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 2.h,
          crossAxisSpacing: 2.w,
          childAspectRatio: 0.68,
        ),
        itemCount: 9,
        itemBuilder: (_, __) => const _ShimmerGridTile(),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              error!,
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
      );
    }

    if (posts.isEmpty) {
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: 40.h),
          child: Text("No posts yet", style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.zero,
      primary: false,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      controller: null,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 2.h,
        crossAxisSpacing: 2.w,
        childAspectRatio: 0.68,
      ),
      itemCount: posts.length,
      itemBuilder: (_, index) {
        final post = posts[index];
        // Use cover image if available, otherwise use first image, otherwise placeholder
        String? imageUrl = post.coverImage.isNotEmpty
            ? post.coverImage
            : (post.image.isNotEmpty ? post.image.first : null);

        // Audio post: colored background + voice URL (same rules as feed)
        final isAudioPost = AudioPostUtils.isReelAudioPost(
          songImage: post.songImage,
          postType: post.postType,
          songs: post.songs,
          videoUrls: post.videoUrl,
          imageUrls: post.image,
        );

        bool isVideoUrl = false;
        String? videoUrlForThumbnail;

        // Video posts only
        if (!isAudioPost && post.videoUrl.isNotEmpty) {
          // If API already gives image/cover image then use image directly instead of thumbnail
          final hasImage = post.image.isNotEmpty && post.image.first.isNotEmpty;
          final hasCover = post.coverImage.isNotEmpty && !_isVideoUrl(post.coverImage);

          // Use image/cover first
          if (hasCover) {
            imageUrl = post.coverImage;
          } else if (hasImage) {
            imageUrl = post.image.first;
          }
          // Only generate video thumbnail when no valid image exists
          else {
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
      },
    );
  }
}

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
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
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

              // Play icon in center for videos
              if (hasVideo)
                Center(
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 32.w,
                  ),
                ),

              // View count at bottom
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

              // Pin icon
              if (post.pinVideo == true)
                Positioned(
                  top: 8.h,
                  left: 8.w,
                  child: Icon(
                    Icons.push_pin,
                    size: 16.w,
                    color: Colors.white,
                  ),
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

    final isPinned = (currentPost as ReelModel).pinVideo ?? false;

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
                  isPinned ? "Unpin from profile" : "Pin to profile",
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () async {
                  Navigator.pop(context);

                  if (post.realPostId == null) {
                    AppSnackbar.showError("Invalid post ID");
                    return;
                  }

                  debugPrint("👉 PIN CLICK: ${post.realPostId}");

                  final success = await provider.togglePinReel(
                    post.realPostId!,
                  );

                  // After success → refresh posts
                  if (success) {
                    debugPrint("🔄 Calling refreshPostsIncremental after pin");

                    Future.microtask(() {
                      if (context.mounted) {
                        final state = context
                            .findAncestorStateOfType<_SocialProfilePageState>();
                        state?._refreshPostsIncremental();
                      }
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

class _RoomGrid extends StatelessWidget {
  const _RoomGrid({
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
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  error!,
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
        ),
      ];
    }

    if (rooms.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 40.h),
            child: Text(
              'No Live yet',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(0.6)),
            ),
          ),
        ),
      ];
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

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return GridView.builder(
        padding: EdgeInsets.zero,
        primary: false,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: _gridDelegate,
        itemCount: 9,
        itemBuilder: (_, __) => const _ShimmerGridTile(),
      );
    }
    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              error!,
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
      );
    }

    if (rooms.isEmpty) {
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: 40.h),
          child: Text("No Live yet", style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.zero,
      primary: false,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 18.h,
        crossAxisSpacing: 18.w,
        childAspectRatio: 0.68,
      ),
      itemCount: rooms.length,
      itemBuilder: (_, index) => _RoomCard(room: rooms[index]),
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
                // Room name badge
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
                // Emoji badge with play icon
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

class _DraftGalleryGrid extends StatelessWidget {
  const _DraftGalleryGrid({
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

    bool isVideoUrl = false;
    String? videoUrlForThumbnail;

    if (imageUrl != null && _isVideoUrl(imageUrl)) {
      if (draft.videoUrl.isNotEmpty) {
        isVideoUrl = true;
        videoUrlForThumbnail = draft.videoUrl.first;
        imageUrl = null;
      }
    }

    final postFromDraft = ReelModel(
      id: draft.id ?? '',
      title: draft.title,
      description: draft.description,
      image: draft.image,
      emoji: draft.emoji,
      videoUrl: draft.videoUrl,
      coverImage: draft.coverImage,
      status: draft.status,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    return _GalleryTile(
      imageUrl: imageUrl,
      videoUrl: videoUrlForThumbnail,
      isVideoThumbnail: isVideoUrl,
      post: postFromDraft,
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
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  error!,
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
        ),
      ];
    }

    if (drafts.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 40.h),
            child: Text(
              'No drafts yet',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(0.6)),
            ),
          ),
        ),
      ];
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

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return GridView.builder(
        padding: EdgeInsets.zero,
        primary: false,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: _gridDelegate,
        itemCount: 9,
        itemBuilder: (_, __) => const _ShimmerGridTile(),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              error!,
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
      );
    }

    if (drafts.isEmpty) {
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: 40.h),
          child: Text("No drafts yet", style: TextStyle(color: Colors.white)),
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: false,
      primary: false,
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 2.h,
        crossAxisSpacing: 2.w,
        childAspectRatio: 0.68,
      ),
      itemCount: drafts.length,
      itemBuilder: (_, index) {
        final draft = drafts[index];

        // Use cover image if available, otherwise use first image, otherwise placeholder
        String? imageUrl = draft.coverImage.isNotEmpty
            ? draft.coverImage
            : (draft.image.isNotEmpty ? draft.image.first : null);

        bool isVideoUrl = false;
        String? videoUrlForThumbnail;

        if (imageUrl != null && _isVideoUrl(imageUrl)) {
          if (draft.videoUrl.isNotEmpty) {
            isVideoUrl = true;
            videoUrlForThumbnail = draft.videoUrl.first;
            imageUrl = null;
          }
        }

        // Map draft to a lightweight ReelModel to reuse _GalleryTile UI
        final postFromDraft = ReelModel(
          id: draft.id ?? '',
          title: draft.title,
          description: draft.description,
          image: draft.image,
          emoji: draft.emoji,
          videoUrl: draft.videoUrl,
          coverImage: draft.coverImage,
          status: draft.status,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        return GestureDetector(
          onTap: onDraftTap != null ? () => onDraftTap!(draft) : null,
          child: _GalleryTile(
            imageUrl: imageUrl,
            videoUrl: videoUrlForThumbnail,
            isVideoThumbnail: isVideoUrl,
            post: postFromDraft,
          ),
        );
      },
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
          // Drag handle
          Container(
            margin: EdgeInsets.only(top: 6.5.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: const Color(0xFF9B9B9B),
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),

          // Options container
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
    final defaultColor = Colors.white;
    final finalTextColor = textColor ?? defaultColor;
    final finalIconColor = iconColor ?? defaultColor;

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
  final String imageUrl;
  final String? firstName;
  final String? lastName;

  const FullImageView({
    super.key,
    required this.imageUrl,
    this.firstName,
    this.lastName,
  });

  @override
  Widget build(BuildContext context) {
    final name = "${firstName ?? ''} ${lastName ?? ''}".trim();

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.95),
      body: Stack(
        children: [
          /// Tap to close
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

          /// Top bar (name + close)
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
  const _ShimmerGridTile({super.key});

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
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const ShimmerPlaceholder({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
  });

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
