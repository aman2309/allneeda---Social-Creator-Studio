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
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/user_initials_avatar.dart';
import 'package:mr_amani_customer_app/core/widgets/video_thumbnail_widget.dart';
import 'package:mr_amani_customer_app/features/reel_draft/data/models/reel_draft_model.dart';
import 'package:mr_amani_customer_app/features/reel_draft/domain/repositories/reel_draft_repository.dart';
import 'package:mr_amani_customer_app/features/reel_draft/domain/usecases/delete_reel_draft.dart';
import 'package:mr_amani_customer_app/features/reel_draft/domain/usecases/get_reel_drafts_by_auth.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/reel_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/repositories/social_reel_repository.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/get_reels_by_auth.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
// UpdateReel import will be needed when edit functionality is implemented
// import 'package:mr_amani_customer_app/features/social_reels/domain/usecases/update_reel.dart';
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
  // UpdateReel will be used when edit navigation is implemented
  // final UpdateReel _updateReel = sl<UpdateReel>();
  final SocialReelRepository _reelRepository = sl<SocialReelRepository>();
  bool _hasInitialized = false;

  late final TabController _tabController;


  bool _hasRetriedProfile = false;


  final ScrollController _scrollController = ScrollController();

  int _currentPage = 1;
  int _limit = 20;
  bool _hasMore = true;

/// Saved template
  List<TemplateModel> _savedTemplates = [];
  bool _isLoadingSavedTemplates = false;
  String? _savedTemplatesError;
  // Future<void> _togglePin(ReelModel post) async {
  //   try {
  //     final postId = post.realPostId;
  //
  //     if (postId == null) {
  //       AppSnackbar.showError("Invalid post", context: context);
  //       return;
  //     }
  //
  //     final result = await _reelRepository.updatePinStatus(postId);
  //
  //     result.fold(
  //           (failure) {
  //         AppSnackbar.showError("Failed to update pin", context: context);
  //       },
  //           (response) {
  //         final bool newPinValue =
  //             response['data']?['pinVideo'] == true;
  //
  //         setState(() {
  //           /// 🔥 CREATE NEW LIST (IMPORTANT)
  //           _posts = _posts.map((p) {
  //             if (p.id == post.id) {
  //               return p.copyWith(pinVideo: newPinValue);
  //             }
  //             return p;
  //           }).toList();
  //
  //           /// 🔥 SORT NEW LIST (NOT MUTATE OLD)
  //           _posts = List.from(_posts)
  //             ..sort((a, b) {
  //               final aPin = (a.pinVideo ?? false) ? 1 : 0;
  //               final bPin = (b.pinVideo ?? false) ? 1 : 0;
  //               return bPin.compareTo(aPin);
  //             });
  //         });
  //
  //         AppSnackbar.showSuccess(
  //           newPinValue ? "Pinned to profile" : "Unpinned from profile",
  //           context: context,
  //         );
  //       },
  //     );
  //   } catch (e) {
  //     AppSnackbar.showError("Something went wrong", context: context);
  //   }
  // }
  @override
  void initState() {
    super.initState();
    // _tabController = TabController(length: 9, vsync: this);
    _tabController = TabController(length: 8, vsync: this);
    // _scrollController.addListener(() {
    //   if (_scrollController.position.pixels >=
    //       _scrollController.position.maxScrollExtent - 200) {
    //     debugPrint("📦 Reached bottom → load more");
    //
    //     loadMorePosts();
    //   }
    // });
    // _scrollController.addListener(() {
    //   if (_scrollController.position.pixels >=
    //       _scrollController.position.maxScrollExtent) {
    //     print("🔥 LOAD MORE TRIGGER");
    //
    //     loadMorePosts();
    //   }
    // });
    _scrollController.addListener(() {
      final position = _scrollController.position;

      /// 🔥 TRIGGER BEFORE END (approx 60% scroll)
      if (position.pixels >= position.maxScrollExtent * 0.6) {
        debugPrint("🔥 EARLY LOAD TRIGGER");

        loadMorePosts();
      }
    });
    // Note: Profile data is loaded via loadPageData() when page becomes visible
  }

  Future<void> _loadSavedTemplates() async {
    setState(() {
      _isLoadingSavedTemplates = true;
      _savedTemplatesError = null;
    });

    try {
      final token = await TokenStorage.getAccessToken();

      final data =
      await TemplateService().getSavedTemplates(token);

      print("📦 SAVED TEMPLATE COUNT: ${data.length}");

      setState(() {
        _savedTemplates = data;
        _isLoadingSavedTemplates = false;
      });
    } catch (e) {
      print("❌ SAVED TEMPLATE ERROR: $e");

      setState(() {
        _isLoadingSavedTemplates = false;
        _savedTemplatesError = "Failed to load templates";
      });
    }
  }

  @override
  void didUpdateWidget(SocialProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Handle shouldRefresh parameter change (when navigating back from create post/story)
    if (widget.shouldRefresh && !oldWidget.shouldRefresh) {
      debugPrint(
        'SocialProfilePage.didUpdateWidget: shouldRefresh changed to true, triggering incremental refresh',
      );
      refreshIncremental();
    }
  }

  /// Called when page becomes visible to load data
  void loadPageData() {
    if (_hasInitialized || !mounted) return;
    _hasInitialized = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final profileProvider = Provider.of<ProfileProvider>(
        context,
        listen: false,
      );
      // Only load profile if not already cached (cache is handled in provider)
      profileProvider.loadProfile();
      _loadPosts();
      _loadRooms();
      _loadSavedReels();
      _loadSavedTemplates();

      _loadDrafts();
    });


  }

  /// Called to refresh data when navigating to this page
  void refreshData() {
    if (!mounted) return;
    // Reset initialization flag to allow reload
    _hasInitialized = false;
    // Reload data
    loadPageData();

  }

  /// Called to refresh only incremental changes (used after creating/deleting content)
  void refreshIncremental() {
    if (!mounted) return;

    debugPrint(
      'SocialProfilePage.refreshIncremental: Starting incremental refresh',
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      try {
        final profileProvider = Provider.of<ProfileProvider>(
          context,
          listen: false,
        );
        // Refresh profile data incrementally (this is usually cached anyway)
        profileProvider.loadProfile();

        // Refresh each tab's data incrementally instead of full reload
        _refreshPostsIncremental();
        _refreshRoomsIncremental();
        _refreshSavedReelsIncremental();
        _refreshDraftsIncremental();

        debugPrint(
          'SocialProfilePage.refreshIncremental: Completed incremental refresh',
        );
      } catch (e) {
        debugPrint('SocialProfilePage.refreshIncremental: Error - $e');
      }
    });
  }

  // /// Refresh posts incrementally without full reload
  // Future<void> _refreshPostsIncremental() async {
  //   if (_isLoadingPosts) return; // Don't refresh if already loading
  //
  //   debugPrint(
  //     'SocialProfilePage._refreshPostsIncremental: Refreshing posts incrementally',
  //   );
  //
  //   try {
  //     final params = const GetReelsByAuthParams(
  //       page: 1,
  //       limit: 10,
  //       status: true,
  //       sortBy: 'created_at',
  //       sortOrder: 'desc',
  //     );
  //
  //     final result = await _getReelsByAuth(params);
  //
  //     if (mounted) {
  //       result.fold(
  //         (failure) {
  //           // On failure, don't update UI - keep existing data
  //           debugPrint(
  //             'SocialProfilePage._refreshPostsIncremental: Failed to refresh posts - $failure',
  //           );
  //         },
  //         (response) {
  //           setState(() {
  //             // _posts = response.data;
  //             _posts = response.data;
  //
  //             /// 🔥 PIN SORT AGAIN
  //             _posts.sort((a, b) {
  //               final aPin = a.pinVideo == true ? 1 : 0;
  //               final bPin = b.pinVideo == true ? 1 : 0;
  //               return bPin.compareTo(aPin);
  //             });
  //           });
  //           debugPrint(
  //             'SocialProfilePage._refreshPostsIncremental: Successfully refreshed ${response.data.length} posts',
  //           );
  //         },
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint('SocialProfilePage._refreshPostsIncremental: Exception - $e');
  //   }
  // }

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
            /// 🔥 PAGINATION LOGIC
            if (_currentPage == 1) {
              _posts = newData;
            } else {
              _posts.addAll(newData);
            }

            /// 🔥 HAS MORE CHECK
            _hasMore = newData.length == _limit;

            /// 🔥 PIN SORT
            _posts = List.from(_posts)
              ..sort((a, b) {
                final aPin = (a.pinVideo ?? false) ? 1 : 0;
                final bPin = (b.pinVideo ?? false) ? 1 : 0;
                return bPin.compareTo(aPin);
              });
          });
        },
      );
    } catch (e) {
      debugPrint("❌ Exception: $e");
    }
  }

  // Future<void> loadMorePosts() async {
  //   if (!_hasMore || _isLoadingPosts) return;
  //
  //   _currentPage++;
  //
  //   debugPrint("📥 Load more → page $_currentPage");
  //
  //   await _refreshPostsIncremental();
  // }
  // Future<void> loadMorePosts() async {
  //   if (!_hasMore || _isLoadingPosts) return;
  //
  //   setState(() {
  //     _isLoadingPosts = true; // 👈 ADD
  //   });
  //
  //   _currentPage++;
  //
  //   print("📥 Load more → page $_currentPage");
  //
  //   await _refreshPostsIncremental();
  //
  //   setState(() {
  //     _isLoadingPosts = false; // 👈 ADD
  //   });
  // }
  Future<void> loadMorePosts() async {
    if (!_hasMore || _isLoadingPosts) return;

    setState(() {
      _isLoadingPosts = true;
    });

    _currentPage++;

    print("📥 Load more → page $_currentPage");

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

  // Future<void> _loadPosts() async {
  //   setState(() {
  //     _isLoadingPosts = true;
  //     _postsError = null;
  //   });
  //
  //   final params = const GetReelsByAuthParams(
  //     page: 1,
  //     limit: 10,
  //     status: true,
  //     sortBy: 'created_at',
  //     sortOrder: 'desc',
  //   );
  //
  //   final result = await _getReelsByAuth(params);
  //
  //   if (mounted) {
  //     result.fold(
  //       (failure) {
  //         setState(() {
  //           _isLoadingPosts = false;
  //           _postsError = _mapFailureToMessage(failure);
  //         });
  //       },
  //       (response) {
  //         setState(() {
  //           _isLoadingPosts = false;
  //           // _posts = response.data;
  //           _posts = response.data;
  //
  //           /// 🔥 PINNED POSTS TOP
  //           _posts.sort((a, b) {
  //             final aPin = a.pinVideo == true ? 1 : 0;
  //             final bPin = b.pinVideo == true ? 1 : 0;
  //             return bPin.compareTo(aPin);
  //           });
  //         });
  //       },
  //     );
  //   }
  // }

  Future<void> _loadPosts() async {
    debugPrint("🚀 _loadPosts START");

    setState(() {
      _isLoadingPosts = true;
      _postsError = null;

      /// 🔥 RESET PAGINATION
      _currentPage = 1;
      _hasMore = true;
    });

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

            /// 🔥 SET DATA
            _posts = List.from(data);

            /// 🔥 HAS MORE CHECK
            _hasMore = data.length == _limit;

            /// 🔥 PINNED POSTS TOP (SAFE)
            _posts.sort((a, b) {
              final aPin = (a.pinVideo ?? false) ? 1 : 0;
              final bPin = (b.pinVideo ?? false) ? 1 : 0;
              return bPin.compareTo(aPin);
            });
          });

          debugPrint("📊 Posts updated: ${_posts.length}");
        },
      );
    } catch (e, stack) {
      debugPrint("🔥 EXCEPTION in _loadPosts: $e");
      debugPrint("📍 STACK: $stack");

      if (!mounted) return;

      setState(() {
        _isLoadingPosts = false;
        _postsError = "Something went wrong";
      });
    }
  }
  Future<void> _loadRooms() async {
    setState(() {
      _isLoadingRooms = true;
      _roomsError = null;
    });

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
          setState(() {
            _isLoadingRooms = false;
            _roomsError = _mapFailureToMessage(failure);
          });
        },
        (response) {
          setState(() {
            _isLoadingRooms = false;
            _rooms = response.data;
          });
        },
      );
    }
  }

  Future<void> _loadSavedReels() async {

    setState(() {
      _isLoadingSavedReels = true;
      _savedReelsError = null;
    });
    _loadSavedTemplates();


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
          });
        },
      );
    }
  }

  Future<void> _loadDrafts() async {
    setState(() {
      _isLoadingDrafts = true;
      _draftsError = null;
    });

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
      _loadRooms(),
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

  void _navigateToSinglePost(
    BuildContext context,
    ReelModel post,
    int index,
    List<ReelModel> posts,
  ) {
    if (post.realPostId == null) return;
    if (posts.length > 1) {
      context.push(
        AppRoutes.socialPostsScroll,
        extra: {
          'posts': posts,
          'initialIndex': index,
        },
      );
    } else {
      context.push('${AppRoutes.socialSinglePost}?postId=${post.realPostId}');
    }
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
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // @override
  // Widget build(BuildContext context) {
  //   final localizations = AppLocalizations.of(context)!;
  //
  //   // Listen to ProfileProvider changes - this will rebuild when profile loads
  //   return Consumer<ProfileProvider>(
  //     builder: (context, profileProvider, _) {
  //       final userProfile = profileProvider.userProfile;
  //       final isLoading = profileProvider.isLoading;
  //
  //       // Show loading indicator while profile is loading
  //       if (isLoading && userProfile == null) {
  //         return Scaffold(
  //           backgroundColor: const Color(0xff111111),
  //           body: const Center(
  //             child: ThemedLoader(),
  //           ),
  //         );
  //       }
  //
  //       // Get name from API if available
  //       String name = '';
  //       if (userProfile != null) {
  //         final firstName = userProfile.firstName.trim();
  //         final lastName = userProfile.lastName.trim();
  //         name = '$firstName $lastName'.trim();
  //       }
  //
  //       // Fallback to provider's profileName if name is empty (shouldn't happen but safety check)
  //       final displayName = name.isNotEmpty
  //           ? name
  //           : (profileProvider.profileName.isNotEmpty
  //                 ? profileProvider.profileName
  //                 : '');
  //
  //       // Get bio and persona from API response if available
  //       final String? bio = userProfile?.bio;
  //       final String? persona = userProfile?.personType;
  //
  //       final editLabel =
  //           localizations.translate('socialProfileEdit') ?? 'Edit';
  //       final shareLabel =
  //           localizations.translate('socialProfileShare') ?? 'Share & Earn';
  //
  //       // Get profile image - check if it's a network URL (not a default asset path)
  //       final profileImagePath = profileProvider.profileImagePath;
  //       final bool hasProfileImage =
  //           profileImagePath.isNotEmpty && profileImagePath.startsWith('http');
  //
  //       String? firstName = userProfile?.firstName;
  //       String? lastName = userProfile?.lastName;
  //       if (firstName == null && lastName == null && displayName.isNotEmpty) {
  //         final parts = displayName.trim().split(RegExp(r'\s+'));
  //         firstName = parts.isNotEmpty ? parts.first : null;
  //         lastName = parts.length > 1 ? parts.sublist(1).join(' ') : null;
  //       }
  //
  //       return _buildContent(
  //         context: context,
  //         localizations: localizations,
  //         profileProvider: profileProvider,
  //         userProfile: userProfile,
  //         name: displayName,
  //         firstName: firstName,
  //         lastName: lastName,
  //         bio: bio,
  //         persona: persona,
  //         editLabel: editLabel,
  //         shareLabel: shareLabel,
  //         hasProfileImage: hasProfileImage,
  //         profileImagePath: profileImagePath,
  //       );
  //     },
  //   );
  // }

  @override
  // Widget build(BuildContext context) {
  //   final localizations = AppLocalizations.of(context)!;
  //
  //   return Consumer<ProfileProvider>(
  //     builder: (context, profileProvider, _) {
  //       final userProfile = profileProvider.userProfile;
  //       final isLoading = profileProvider.isLoading;
  //
  //       /// 🔥 LOADING STATE (SAFE)
  //       if (isLoading && userProfile == null) {
  //         return const Scaffold(
  //           backgroundColor: Color(0xff111111),
  //           body: Center(
  //             child: ThemedLoader(),
  //           ),
  //         );
  //       }
  //
  //       /// 🔥 NAME BUILD (SAFE)
  //       String name = '';
  //       if (userProfile != null) {
  //         final first = (userProfile.firstName ?? '').trim();
  //         final last = (userProfile.lastName ?? '').trim();
  //         name = '$first $last'.trim();
  //       }
  //
  //       /// 🔥 FALLBACK NAME
  //       final displayName = name.isNotEmpty
  //           ? name
  //           : (profileProvider.profileName.isNotEmpty
  //           ? profileProvider.profileName
  //           : '');
  //
  //       /// 🔥 EXTRA DATA
  //       final String? bio = userProfile?.bio;
  //       final String? persona = userProfile?.personType;
  //
  //       /// 🔥 LOCALIZED LABELS (SAFE)
  //       final editLabel =
  //           localizations.translate('socialProfileEdit') ?? 'Edit';
  //
  //       final shareLabel =
  //           localizations.translate('socialProfileShare') ?? 'Share & Earn';
  //
  //       /// 🔥 PROFILE IMAGE CHECK
  //       final profileImagePath = profileProvider.profileImagePath;
  //       final bool hasProfileImage =
  //           profileImagePath.isNotEmpty &&
  //               profileImagePath.startsWith('http');
  //
  //       /// 🔥 FIRST / LAST NAME SAFE EXTRACTION
  //       String? firstName = userProfile?.firstName;
  //       String? lastName = userProfile?.lastName;
  //
  //       if ((firstName == null || firstName.isEmpty) &&
  //           (lastName == null || lastName.isEmpty) &&
  //           displayName.isNotEmpty) {
  //         final parts = displayName.trim().split(RegExp(r'\s+'));
  //
  //         firstName = parts.isNotEmpty ? parts.first : null;
  //         lastName = parts.length > 1
  //             ? parts.sublist(1).join(' ')
  //             : null;
  //       }
  //
  //       /// 🔥 FINAL UI CALL
  //       return _buildContent(
  //         context: context,
  //         localizations: localizations,
  //         profileProvider: profileProvider,
  //         userProfile: userProfile,
  //         name: displayName,
  //         firstName: firstName,
  //         lastName: lastName,
  //         bio: bio,
  //         persona: persona,
  //         editLabel: editLabel,
  //         shareLabel: shareLabel,
  //         hasProfileImage: hasProfileImage,
  //         profileImagePath: profileImagePath,
  //       );
  //     },
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    /// ✅ 🔥 LOAD DATA ONLY ONCE (IMPORTANT)
    if (!_hasInitialized) {
      loadPageData(); // already tumhare code me hai
    }

    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, _) {
        final userProfile = profileProvider.userProfile;
        final isLoading = profileProvider.isLoading;

        /// 🔥 LOADING STATE (SAFE)
        if (isLoading && userProfile == null) {
          return const Scaffold(
            backgroundColor: Color(0xff111111),
            body: Center(
              child: ThemedLoader(),
            ),
          );
        }

        /// 🔥 NAME BUILD (SAFE)
        String name = '';
        if (userProfile != null) {
          final first = (userProfile.firstName ?? '').trim();
          final last = (userProfile.lastName ?? '').trim();
          name = '$first $last'.trim();
        }

        /// 🔥 FALLBACK NAME
        final displayName = name.isNotEmpty
            ? name
            : (profileProvider.profileName.isNotEmpty
            ? profileProvider.profileName
            : '');

        /// 🔥 EXTRA DATA
        final String? bio = userProfile?.bio;
        final String? persona = userProfile?.personType;

        /// 🔥 LOCALIZED LABELS
        final editLabel =
            localizations.translate('socialProfileEdit') ?? 'Edit';

        final shareLabel =
            localizations.translate('socialProfileShare') ?? 'Share & Earn';

        /// 🔥 PROFILE IMAGE CHECK
        final profileImagePath = profileProvider.profileImagePath;
        final bool hasProfileImage =
            profileImagePath.isNotEmpty &&
                profileImagePath.startsWith('http');

        /// 🔥 NAME SPLIT SAFE
        String? firstName = userProfile?.firstName;
        String? lastName = userProfile?.lastName;

        if ((firstName == null || firstName.isEmpty) &&
            (lastName == null || lastName.isEmpty) &&
            displayName.isNotEmpty) {
          final parts = displayName.trim().split(RegExp(r'\s+'));

          firstName = parts.isNotEmpty ? parts.first : null;
          lastName =
          parts.length > 1 ? parts.sublist(1).join(' ') : null;
        }

        /// 🔥 FINAL UI CALL (NO CHANGE)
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
  //
  // Widget _buildContent({
  //   required BuildContext context,
  //   required AppLocalizations localizations,
  //   required ProfileProvider profileProvider,
  //   required UserProfile? userProfile,
  //   required String name,
  //   String? firstName,
  //   String? lastName,
  //   required String? bio,
  //   required String? persona,
  //   required String editLabel,
  //   required String shareLabel,
  //   required bool hasProfileImage,
  //   required String profileImagePath,
  // }) {
  //   // Build stats list - use API data if available, otherwise use local data or 0
  //   // 🔍 DEBUG PRINTS
  //   print("===== PROFILE STATS DEBUG =====");
  //   print("userProfile: $userProfile");
  //   print("postCount: ${userProfile?.postCount}");
  //   print("followersCount: ${userProfile?.followersCount}");
  //   print("followingCount: ${userProfile?.followingCount}");
  //   print("likeCount: ${userProfile?.likeCount}");
  //   print("local posts length: ${_posts.length}");
  //   print("================================");
  //   // final stats = [
  //   //   // Posts count - use API postCount if available, otherwise use local posts length
  //   //
  //   //   _ProfileStatData(
  //   //     value: userProfile != null
  //   //         ? '${userProfile.postCount ?? _posts.length}'
  //   //         : '${_posts.length}',
  //   //     label: localizations.translate('socialProfileStatPosts') ?? 'Post',
  //   //   ),
  //   //   // Followers - use API followersCount if available
  //   //   _ProfileStatData(
  //   //     value: userProfile != null ? '${userProfile.followersCount ?? 0}' : '0',
  //   //     label:
  //   //         localizations.translate('socialProfileStatFollowers') ??
  //   //         'Followers',
  //   //   ),
  //   //   // Followings - use API followingCount if available
  //   //   _ProfileStatData(
  //   //     value: userProfile != null ? '${userProfile.followingCount ?? 0}' : '0',
  //   //     label:
  //   //         localizations.translate('socialProfileStatFollowings') ??
  //   //         'Followings',
  //   //   ),
  //   //   // Liked - use API likeCount if available
  //   //   _ProfileStatData(
  //   //     value: userProfile != null ? '${userProfile.likeCount ?? 0}' : '0',
  //   //     label: localizations.translate('socialProfileStatLiked') ?? 'Liked',
  //   //   ),
  //   // ];
  //
  //   // // 🔥 AUTO FIX: if counts null aaye to API dubara call karo
  //   // if (userProfile != null &&
  //   //     userProfile.postCount == null &&
  //   //     userProfile.likeCount == null) {
  //   //
  //   //   print("🚨 Counts null detected → calling GET profile again");
  //   //
  //   //   Future.microtask(() {
  //   //     profileProvider.loadProfile(forceRefresh: true);
  //   //   });
  //   // }
  //
  //   if (!_hasRetriedProfile &&
  //       userProfile != null &&
  //       userProfile.postCount == null &&
  //       userProfile.likeCount == null) {
  //
  //     _hasRetriedProfile = true;
  //
  //     print("🚨 Counts null → retrying GET profile ONCE");
  //
  //     Future.delayed(const Duration(microseconds:500 ), () {
  //       profileProvider.loadProfile(forceRefresh: true);
  //     });
  //   }
  //   final postCount = userProfile?.postCount ?? _posts.length;
  //   final followersCount = userProfile?.followersCount ?? 0;
  //   final followingCount = userProfile?.followingCount ?? 0;
  //   final likeCount = userProfile?.likeCount ?? 0;
  //
  //   final stats = [
  //     _ProfileStatData(
  //       value: '$postCount',
  //       label: localizations.translate('socialProfileStatPosts') ?? 'Post',
  //     ),
  //     _ProfileStatData(
  //       value: '$followersCount',
  //       label: localizations.translate('socialProfileStatFollowers') ?? 'Followers',
  //     ),
  //     _ProfileStatData(
  //       value: '$followingCount',
  //       label: localizations.translate('socialProfileStatFollowings') ?? 'Followings',
  //     ),
  //     _ProfileStatData(
  //       value: '$likeCount',
  //       label: localizations.translate('socialProfileStatLiked') ?? 'Liked',
  //     ),
  //   ];
  //   // Build Stack children list
  //   final stackChildren = <Widget>[
  //     SafeArea(
  //       bottom: false,
  //       child: RefreshIndicator(
  //         onRefresh: _refreshProfile,
  //         color: AppColors.dashboardPink,
  //         child: Padding(
  //           padding: EdgeInsets.fromLTRB(8.w, 20.h, 8.w, 10.h),
  //           child: SingleChildScrollView(
  //             physics: AlwaysScrollableScrollPhysics(),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 // Check if user is already an influencer from profile data
  //                 _ProfileQuickActions(
  //                   isInfluencer: userProfile?.influencer != null,
  //                   profileName: name,
  //                   name: name,
  //                   bio: bio,
  //                 ),
  //                 SizedBox(height: 20.h),
  //                 _ProfileOverviewSection(
  //                   profileImagePath: hasProfileImage ? profileImagePath : null,
  //                   firstName: firstName,
  //                   lastName: lastName,
  //                   name: name,
  //                   bio: bio,
  //                   persona: persona,
  //                   editLabel: editLabel,
  //                   shareLabel: shareLabel,
  //                   // onEditTap: () async {
  //                   //   await context.push(AppRoutes.socialProfileEdit);
  //                   //   // Reload profile when returning from edit (force refresh to get updated data)
  //                   //   profileProvider.loadProfile(forceRefresh: true);
  //                   // },
  //                   onEditTap: () async {
  //                     await context.push(AppRoutes.socialProfileEdit);
  //
  //                     print("🟡 Returned from Edit Screen");
  //
  //                     // 🔥 Delay to avoid update API overwrite issue
  //                     Future.delayed(const Duration(seconds: 2), () async {
  //                       print("🟢 Calling GET profile after delay...");
  //
  //                       await profileProvider.loadProfile(forceRefresh: true);
  //
  //                       print("✅ GET profile refreshed after update");
  //                     });
  //                   },
  //                   onShareTap: () {
  //                     final shareText =
  //                         'Check out $name on Mr Amani!${bio != null && bio.isNotEmpty ? '\n\n$bio' : ''}';
  //                     Share.share(shareText);
  //                   },
  //                   isInfluencer: userProfile?.influencer != null,
  //                   profileProvider: profileProvider,
  //                 ),
  //                 // Only show "Become an Influencer" related buttons if user doesn't have influencer data
  //                 if (userProfile?.influencer == null) ...[
  //                   SizedBox(height: 12.h),
  //                   _BecomeInfluencerButton(
  //                     onTap: () async {
  //                       await context.push(AppRoutes.socialBecomeCreator);
  //                       // Reload profile when returning to get updated influencer status
  //                       profileProvider.loadProfile(forceRefresh: true);
  //                     },
  //                   ),
  //                   SizedBox(height: 8.h),
  //                   const _AlneedaStudioButton(),
  //                 ],
  //                 SizedBox(height: 22.h),
  //                 ///Post Followers Following Liked
  //                 _ProfileStatsRow(stats: stats),
  //                 SizedBox(height: 28.h),
  //                 _ProfileTabBar(controller: _tabController),
  //                 SizedBox(height: 12.h),
  //                 SizedBox(
  //                   // height: 580,
  //                  // height:  MediaQuery.of(context).size.height * 1.3,
  //                   child: TabBarView(
  //                     controller: _tabController,
  //                     physics: const NeverScrollableScrollPhysics(), // 🔥 important
  //                     // physics: const BouncingScrollPhysics(),
  //                     children: [
  //                       // _ProfileGalleryGrid(
  //                       //   posts: _posts,
  //                       //   isLoading: _isLoadingPosts,
  //                       //   error: _postsError,
  //                       //   onRetry: _loadPosts,
  //                       //   onPostTap: (post, index) => _navigateToSinglePost(context, post, index, _posts),
  //                       //   scrollController: _scrollController, // 👈 ADD THIS
  //                       //
  //                       // ),
  //                       _ProfileGalleryGrid(
  //                         posts: _posts
  //                             .where((p) => p.videoUrl.isNotEmpty)
  //                             .toList(),
  //                         isLoading: _isLoadingPosts,
  //                         error: _postsError,
  //                         onRetry: _loadPosts,
  //                         onPostTap: (post, index) => _navigateToSinglePost(
  //                           context,
  //                           post,
  //                           index,
  //                           _posts.where((p) => p.videoUrl.isNotEmpty).toList(),
  //                         ),
  //                         scrollController: _scrollController, // 👈 ADD THIS
  //
  //                       ),
  //                       _ProfileGalleryGrid(
  //                         posts: _posts
  //                             .where((p) =>
  //                                 p.image.isNotEmpty && p.videoUrl.isEmpty)
  //                             .toList(),
  //                         isLoading: _isLoadingPosts,
  //                         error: _postsError,
  //                         onRetry: _loadPosts,
  //                         onPostTap: (post, index) => _navigateToSinglePost(
  //                           context,
  //                           post,
  //                           index,
  //                           _posts
  //                               .where((p) =>
  //                                   p.image.isNotEmpty && p.videoUrl.isEmpty)
  //                               .toList(),
  //                         ),
  //                         scrollController: _scrollController, // 👈 ADD THIS
  //
  //                       ),
  //                       _ProfileGalleryGrid(
  //                         posts: _posts
  //                             .where((p) =>
  //                                 p.songImage != null &&
  //                                 p.songImage!.startsWith('#'))
  //                             .toList(),
  //                         isLoading: _isLoadingPosts,
  //                         error: _postsError,
  //                         onRetry: _loadPosts,
  //                         onPostTap: (post, index) => _navigateToSinglePost(
  //                           context,
  //                           post,
  //                           index,
  //                           _posts
  //                               .where((p) =>
  //                                   p.songImage != null &&
  //                                   p.songImage!.startsWith('#'))
  //                               .toList(),
  //                         ),
  //                         scrollController: _scrollController, // 👈 ADD THIS
  //
  //                       ),
  //                       _RoomGrid(
  //                         rooms: _rooms,
  //                         isLoading: _isLoadingRooms,
  //                         error: _roomsError,
  //                         onRetry: _loadRooms,
  //                       ),
  //                       _ProfileGalleryGrid(
  //                         posts: _posts
  //                             .where((p) =>
  //                                 p.videoUrl.isNotEmpty &&
  //                                 p.isVisibility == false)
  //                             .toList(),
  //                         isLoading: _isLoadingPosts,
  //                         error: _postsError,
  //                         onRetry: _loadPosts,
  //                         onPostTap: (post, index) => _navigateToSinglePost(
  //                           context,
  //                           post,
  //                           index,
  //                           _posts
  //                               .where((p) =>
  //                                   p.videoUrl.isNotEmpty &&
  //                                   p.isVisibility == false)
  //                               .toList(),
  //                         ),
  //                         showFullCaption: true,
  //                         scrollController: _scrollController, // 👈 ADD THIS
  //
  //                       ),
  //                       // _ProfileGalleryGrid(
  //                       //   posts: _savedReels,
  //                       //   isLoading: _isLoadingSavedReels,
  //                       //   error: _savedReelsError,
  //                       //   onRetry: _loadSavedReels,
  //                       //   onPostTap: (post, index) => _navigateToSinglePost(context, post, index, _savedReels),
  //                       //   scrollController: _scrollController, // 👈 ADD THIS
  //                       //
  //                       // ),
  //                       CustomScrollView(
  //                         // controller: _scrollController,
  //                         slivers: [
  //
  //                           /// 🔥 SAVED REELS
  //                           SliverPadding(
  //                             padding: EdgeInsets.all(4),
  //                             sliver: SliverGrid(
  //                               delegate: SliverChildBuilderDelegate(
  //                                     (context, index) {
  //                                   final post = _savedReels[index];
  //
  //                                   return GestureDetector(
  //                                     onTap: () => _navigateToSinglePost(
  //                                         context, post, index, _savedReels),
  //                                     child: Image.network(
  //                                       post.image.isNotEmpty ? post.image.first : '',
  //                                       fit: BoxFit.cover,
  //                                     ),
  //                                   );
  //                                 },
  //                                 childCount: _savedReels.length,
  //                               ),
  //                               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
  //                                 crossAxisCount: 3,
  //                                 crossAxisSpacing: 4,
  //                                 mainAxisSpacing: 4,
  //                                 childAspectRatio: 0.7,
  //                               ),
  //                             ),
  //                           ),
  //
  //                           /// 🔥 TITLE
  //                           if (_savedTemplates.isNotEmpty)
  //                             SliverToBoxAdapter(
  //                               child: Padding(
  //                                 padding: EdgeInsets.symmetric(vertical: 10.h),
  //                                 child: Text(
  //                                   "Saved Templates",
  //                                   style: TextStyle(color: Colors.white, fontSize: 16.sp),
  //                                 ),
  //                               ),
  //                             ),
  //
  //                           /// 🔥 LOADING
  //                           if (_isLoadingSavedTemplates)
  //                             SliverToBoxAdapter(
  //                               child: Center(child: CircularProgressIndicator()),
  //                             ),
  //
  //                           /// 🔥 EMPTY
  //                           if (!_isLoadingSavedTemplates && _savedTemplates.isEmpty)
  //                             SliverToBoxAdapter(
  //                               child: Padding(
  //                                 padding: EdgeInsets.all(20),
  //                                 child: Center(
  //                                   child: Text(
  //                                     "No Saved Templates",
  //                                     style: TextStyle(color: Colors.white),
  //                                   ),
  //                                 ),
  //                               ),
  //                             ),
  //
  //                           /// 🔥 TEMPLATE GRID
  //                           SliverPadding(
  //                             padding: EdgeInsets.all(4),
  //                             sliver: SliverGrid(
  //                               delegate: SliverChildBuilderDelegate(
  //                                     (context, index) {
  //                                   final template = _savedTemplates[index];
  //
  //                                   return GestureDetector(
  //                                     onTap: () {
  //                                       print("🚀 OPEN TEMPLATE: ${template.templateId}");
  //                                     },
  //                                     child: ClipRRect(
  //                                       borderRadius: BorderRadius.circular(10),
  //                                       child: Image.network(
  //                                         template.previewImage,
  //                                         fit: BoxFit.cover,
  //                                       ),
  //                                     ),
  //                                   );
  //                                 },
  //                                 childCount: _savedTemplates.length,
  //                               ),
  //                               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
  //                                 crossAxisCount: 3,
  //                                 crossAxisSpacing: 4,
  //                                 mainAxisSpacing: 4,
  //                                 childAspectRatio: 0.7,
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                       _DraftGalleryGrid(
  //                         drafts: _drafts,
  //                         isLoading: _isLoadingDrafts,
  //                         error: _draftsError,
  //                         onRetry: _loadDrafts,
  //                         onDraftTap: (draft) =>
  //                             _showDraftOptionsBottomSheet(context, draft),
  //
  //                       ),
  //                       _ProfileGalleryGrid(
  //                         posts: const [],
  //                         isLoading: false,
  //                         error: null,
  //                         onRetry: _loadPosts,
  //                         onPostTap: (post, index) => _navigateToSinglePost(context, post, index, _posts),
  //                         scrollController: _scrollController, // 👈 ADD THIS
  //
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),
  //     ),
  //   ];
  //
  //   // Add loading overlay if deleting post
  //   if (_isDeletingPost) {
  //     stackChildren.add(
  //       Container(
  //         color: Colors.black.withOpacity(0.5),
  //         child: const Center(
  //           child: ThemedLoader(),
  //         ),
  //       ),
  //     );
  //   }
  //
  //   return Scaffold(
  //     backgroundColor: Color(0xff111111),
  //     body: Stack(children: stackChildren),
  //   );
  // }

  // double getDynamicGridHeight({
  //   required int itemCount,
  //   required double screenWidth,
  //   int crossAxisCount = 3,
  //   double spacing = 2,
  //   double aspectRatio = 0.68,
  // }) {
  //   if (itemCount == 0) return 0;
  //
  //   final totalSpacing = spacing * (crossAxisCount - 1);
  //   final itemWidth = (screenWidth - totalSpacing) / crossAxisCount;
  //
  //   final itemHeight = itemWidth / aspectRatio;
  //
  //   final rows = (itemCount / crossAxisCount).ceil();
  //
  //   final totalHeight = (rows * itemHeight) + ((rows - 1) * spacing);
  //
  //   return totalHeight;
  // }

  double getDynamicGridHeight({
    required int itemCount,
    required double screenWidth,
    int crossAxisCount = 3,
    double spacing = 4,
    double childAspectRatio = 0.68,
  }) {
    /// ✅ EMPTY STATE
    if (itemCount <= 0) {
      return 250.h;
    }

    /// ✅ ROW COUNT
    final rows = (itemCount / crossAxisCount).ceil();

    /// ✅ ITEM WIDTH
    final totalSpacing = spacing * (crossAxisCount - 1);

    final itemWidth =
        (screenWidth - totalSpacing - 16.w) / crossAxisCount;

    /// ✅ ITEM HEIGHT
    final itemHeight = itemWidth / childAspectRatio;

    /// ✅ FINAL HEIGHT
    final totalHeight =
        (rows * itemHeight) + ((rows - 1) * spacing);

    /// ✅ EXTRA BOTTOM SAFE SPACE
    return totalHeight + 40.h;
  }
  double getCurrentTabHeight(double screenWidth) {
    final videoPosts =
    _posts.where((p) => p.videoUrl.isNotEmpty).toList();

    final imagePosts =
    _posts.where((p) =>
    p.image.isNotEmpty &&
        p.videoUrl.isEmpty).toList();

    final audioPosts =
    _posts.where((p) =>
    p.songImage != null &&
        p.songImage!.startsWith('#')).toList();

    final privatePosts =
    _posts.where((p) => p.isVisibility == false).toList();

    switch (_tabController.index) {

    /// VIDEO
      case 0:
        return getDynamicGridHeight(
          itemCount: videoPosts.length,
          screenWidth: screenWidth,
        );

    /// IMAGE
      case 1:
        return getDynamicGridHeight(
          itemCount: imagePosts.length,
          screenWidth: screenWidth,
        );

    /// AUDIO
      case 2:
        return getDynamicGridHeight(
          itemCount: audioPosts.length,
          screenWidth: screenWidth,
        );

    /// LIVE
      case 3:
        return getDynamicGridHeight(
          itemCount: _rooms.length,
          screenWidth: screenWidth,
        );

    /// PRIVATE
      case 4:
        return getDynamicGridHeight(
          itemCount: privatePosts.length,
          screenWidth: screenWidth,
        );

    /// SAVED
      case 5:
        return getDynamicGridHeight(
          itemCount: _savedReels.length,
          screenWidth: screenWidth,
        );

    /// DRAFT
      case 6:
        return getDynamicGridHeight(
          itemCount: _drafts.length,
          screenWidth: screenWidth,
        );

    /// REPOST
      case 7:
        return getDynamicGridHeight(
          itemCount: privatePosts.length,
          screenWidth: screenWidth,
        );

      default:
        return 400.h;
    }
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
    final screenWidth = MediaQuery.of(context).size.width;

    final videoPosts = _posts.where((p) => p.videoUrl.isNotEmpty).toList();
    final imagePosts = _posts.where((p) => p.image.isNotEmpty && p.videoUrl.isEmpty).toList();
    final audioPosts = _posts.where((p) => p.songImage != null && p.songImage!.startsWith('#')).toList();
    final privatePosts = _posts.where((p) => p.isVisibility == false).toList();
    final stats = [
      _ProfileStatData(value: '$postCount', label: 'Post'),
      _ProfileStatData(value: '$followersCount', label: 'Followers'),
      _ProfileStatData(value: '$followingCount', label: 'Followings'),
      _ProfileStatData(value: '$likeCount', label: 'Liked'),
    ];

    return Scaffold(
      backgroundColor: const Color(0xff111111),
      body: Stack(
        children: [
          SafeArea(
            child: RefreshIndicator(
              onRefresh: _refreshProfile,
              color: AppColors.dashboardPink,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(8.w, 20.h, 8.w, 10.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// HEADER
                      _ProfileQuickActions(
                        isInfluencer: userProfile?.influencer != null,
                        profileName: name,
                        name: name,
                        bio: bio,
                      ),

                      SizedBox(height: 20.h),

                      _ProfileOverviewSection(
                        profileImagePath:
                        hasProfileImage ? profileImagePath : null,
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

                      if (userProfile?.influencer == null) ...[
                        SizedBox(height: 12.h),
                        _BecomeInfluencerButton(
                          onTap: () async {
                            await context.push(
                                AppRoutes.socialBecomeCreator);
                            profileProvider.loadProfile(forceRefresh: true);
                          },
                          followersCount: followersCount, // 🔥 ADD THIS

                        ),
                        SizedBox(height: 8.h),
                        const _AlneedaStudioButton(),
                      ],

                      SizedBox(height: 22.h),

                      _ProfileStatsRow(stats: stats),

                      SizedBox(height: 28.h),

                      /// TAB BAR
                      _ProfileTabBar(controller: _tabController),

                      SizedBox(height: 12.h),


                      // LayoutBuilder(
                      //   builder: (context, constraints) {
                      //     return ConstrainedBox(
                      //       constraints: BoxConstraints(
                      //         minHeight: constraints.maxHeight,
                      //       ),
                      //       child:TabBarView(
                      //         controller: _tabController,
                      //         physics: const NeverScrollableScrollPhysics(),
                      //         children: [
                      //
                      //           /// 1️⃣ VIDEO
                      //           _ProfileGalleryGrid(
                      //             posts: _posts.where((p) => p.videoUrl.isNotEmpty).toList(),
                      //             isLoading: _isLoadingPosts,
                      //             error: _postsError,
                      //             onRetry: _loadPosts,
                      //             onPostTap: (post, index) =>
                      //                 _navigateToSinglePost(
                      //                   context,
                      //                   post,
                      //                   index,
                      //                   _posts.where((p) => p.videoUrl.isNotEmpty).toList(),
                      //                 ),
                      //             scrollController: _scrollController,
                      //           ),
                      //
                      //           /// 2️⃣ IMAGES
                      //           _ProfileGalleryGrid(
                      //             posts: _posts.where((p) =>
                      //             p.image.isNotEmpty && p.videoUrl.isEmpty).toList(),
                      //             isLoading: _isLoadingPosts,
                      //             error: _postsError,
                      //             onRetry: _loadPosts,
                      //             onPostTap: (post, index) =>
                      //                 _navigateToSinglePost(
                      //                   context,
                      //                   post,
                      //                   index,
                      //                   _posts.where((p) =>
                      //                   p.image.isNotEmpty && p.videoUrl.isEmpty).toList(),
                      //                 ),
                      //             scrollController: _scrollController,
                      //           ),
                      //
                      //           /// 3️⃣ AUDIO
                      //           _ProfileGalleryGrid(
                      //             posts: _posts.where((p) =>
                      //             p.songImage != null &&
                      //                 p.songImage!.startsWith('#')).toList(),
                      //             isLoading: _isLoadingPosts,
                      //             error: _postsError,
                      //             onRetry: _loadPosts,
                      //             onPostTap: (post, index) =>
                      //                 _navigateToSinglePost(
                      //                   context,
                      //                   post,
                      //                   index,
                      //                   _posts.where((p) =>
                      //                   p.songImage != null &&
                      //                       p.songImage!.startsWith('#')).toList(),
                      //                 ),
                      //             scrollController: _scrollController,
                      //           ),
                      //
                      //           /// 4️⃣ LIVE
                      //           _RoomGrid(
                      //             rooms: _rooms,
                      //             isLoading: _isLoadingRooms,
                      //             error: _roomsError,
                      //             onRetry: _loadRooms,
                      //           ),
                      //
                      //           /// 5️⃣ PRIVATE
                      //           _ProfileGalleryGrid(
                      //             posts: _posts.where((p) => p.isVisibility == false).toList(),
                      //             isLoading: _isLoadingPosts,
                      //             error: _postsError,
                      //             onRetry: _loadPosts,
                      //             onPostTap: (post, index) =>
                      //                 _navigateToSinglePost(
                      //                   context,
                      //                   post,
                      //                   index,
                      //                   _posts.where((p) => p.isVisibility == false).toList(),
                      //                 ),
                      //             scrollController: _scrollController,
                      //           ),
                      //
                      //           _ProfileGalleryGrid(
                      //             posts: _savedReels,
                      //             isLoading: _isLoadingSavedReels,
                      //             error: _savedReelsError,
                      //             onRetry: _loadSavedReels,
                      //             onPostTap: (post, index) =>
                      //                 _navigateToSinglePost(
                      //                   context,
                      //                   post,
                      //                   index,
                      //                   _savedReels,
                      //                 ),
                      //             scrollController: _scrollController,
                      //           ),
                      //
                      //           // CustomScrollView(
                      //           //   // controller: _scrollController,
                      //           //   slivers: [
                      //           //
                      //           //     /// 🔥 SAVED REELS
                      //           //     // SliverPadding(
                      //           //     //   padding: EdgeInsets.all(4),
                      //           //     //   sliver: SliverGrid(
                      //           //     //     delegate: SliverChildBuilderDelegate(
                      //           //     //           (context, index) {
                      //           //     //         final post = _savedReels[index];
                      //           //     //
                      //           //     //         return GestureDetector(
                      //           //     //           onTap: () => _navigateToSinglePost(
                      //           //     //               context, post, index, _savedReels),
                      //           //     //           child: Image.network(
                      //           //     //             post.image.isNotEmpty ? post.image.first : '',
                      //           //     //             fit: BoxFit.cover,
                      //           //     //           ),
                      //           //     //         );
                      //           //     //       },
                      //           //     //       childCount: _savedReels.length,
                      //           //     //     ),
                      //           //     //     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      //           //     //       crossAxisCount: 3,
                      //           //     //       crossAxisSpacing: 4,
                      //           //     //       mainAxisSpacing: 4,
                      //           //     //       childAspectRatio: 0.7,
                      //           //     //     ),
                      //           //     //   ),
                      //           //     // ),
                      //           //     _ProfileGalleryGrid(
                      //           //       posts: _savedReels,
                      //           //       isLoading: _isLoadingSavedReels,
                      //           //       error: _savedReelsError,
                      //           //       onRetry: _loadSavedReels,
                      //           //       onPostTap: (post, index) =>
                      //           //           _navigateToSinglePost(
                      //           //             context,
                      //           //             post,
                      //           //             index,
                      //           //             _savedReels,
                      //           //           ),
                      //           //       scrollController: _scrollController,
                      //           //     ),
                      //           //     /// 🔥 TITLE
                      //           //     if (_savedTemplates.isNotEmpty)
                      //           //       SliverToBoxAdapter(
                      //           //         child: Padding(
                      //           //           padding: EdgeInsets.symmetric(vertical: 10.h),
                      //           //           child: Text(
                      //           //             "Saved Templates",
                      //           //             style: TextStyle(color: Colors.white, fontSize: 16.sp),
                      //           //           ),
                      //           //         ),
                      //           //       ),
                      //           //
                      //           //     /// 🔥 LOADING
                      //           //     // if (_isLoadingSavedTemplates)
                      //           //     //   SliverToBoxAdapter(
                      //           //     //     child: Center(child: CircularProgressIndicator()),
                      //           //     //   ),
                      //           //
                      //           //     /// 🔥 EMPTY
                      //           //     if (!_isLoadingSavedTemplates && _savedTemplates.isEmpty)
                      //           //       SliverToBoxAdapter(
                      //           //         child: Padding(
                      //           //           padding: EdgeInsets.all(20),
                      //           //           child: Center(
                      //           //             child: Text(
                      //           //               "No Saved Templates",
                      //           //               style: TextStyle(color: Colors.white),
                      //           //             ),
                      //           //           ),
                      //           //         ),
                      //           //       ),
                      //           //
                      //           //     /// 🔥 TEMPLATE GRID
                      //           //     SliverPadding(
                      //           //       padding: EdgeInsets.all(4),
                      //           //       sliver: SliverGrid(
                      //           //         delegate: SliverChildBuilderDelegate(
                      //           //               (context, index) {
                      //           //             final template = _savedTemplates[index];
                      //           //
                      //           //             return GestureDetector(
                      //           //               onTap: () {
                      //           //                 print("🚀 OPEN TEMPLATE: ${template.templateId}");
                      //           //               },
                      //           //               child: ClipRRect(
                      //           //                 borderRadius: BorderRadius.circular(10),
                      //           //                 child: Image.network(
                      //           //                   template.previewImage,
                      //           //                   fit: BoxFit.cover,
                      //           //                 ),
                      //           //               ),
                      //           //             );
                      //           //           },
                      //           //           childCount: _savedTemplates.length,
                      //           //         ),
                      //           //         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      //           //           crossAxisCount: 3,
                      //           //           crossAxisSpacing: 4,
                      //           //           mainAxisSpacing: 4,
                      //           //           childAspectRatio: 0.7,
                      //           //         ),
                      //           //       ),
                      //           //     ),
                      //           //   ],
                      //           // ),
                      //
                      //
                      //           /// 7️⃣ DRAFT
                      //           _DraftGalleryGrid(
                      //             drafts: _drafts,
                      //             isLoading: _isLoadingDrafts,
                      //             error: _draftsError,
                      //             onRetry: _loadDrafts,
                      //             onDraftTap: (draft) =>
                      //                 _showDraftOptionsBottomSheet(context, draft),
                      //           ),
                      //
                      //           /// 8️⃣ REPOST
                      //           _ProfileGalleryGrid(
                      //             posts: _posts.where((p) => p.isVisibility == false).toList(),
                      //             isLoading: _isLoadingPosts,
                      //             error: _postsError,
                      //             onRetry: _loadPosts,
                      //             onPostTap: (post, index) =>
                      //                 _navigateToSinglePost(
                      //                   context,
                      //                   post,
                      //                   index,
                      //                   _posts.where((p) => p.isVisibility == false).toList(),
                      //                 ),
                      //             scrollController: _scrollController,
                      //           ),
                      //         ],
                      //       ),
                      //     );
                      //   },
                      // ),
                      // SizedBox(
                      //     // height: _posts.lengthMediaQuery.of(context).size.height * 0.85, // ✅ FIXED HEIGHT
                      //
                      //     height: getDynamicGridHeight(
                      //       itemCount: videoPosts.length,
                      //       screenWidth: screenWidth,
                      //     ),
                      //     child:TabBarView(
                      //       controller: _tabController,
                      //       physics: const NeverScrollableScrollPhysics(),
                      //       children: [
                      //
                      //         /// 1️⃣ VIDEO
                      //         _ProfileGalleryGrid(
                      //           posts: _posts.where((p) => p.videoUrl.isNotEmpty).toList(),
                      //           isLoading: _isLoadingPosts,
                      //           error: _postsError,
                      //           onRetry: _loadPosts,
                      //           onPostTap: (post, index) =>
                      //               _navigateToSinglePost(
                      //                 context,
                      //                 post,
                      //                 index,
                      //                 _posts.where((p) => p.videoUrl.isNotEmpty).toList(),
                      //               ),
                      //           scrollController: _scrollController,
                      //         ),
                      //
                      //         /// 2️⃣ IMAGES
                      //         _ProfileGalleryGrid(
                      //           posts: _posts.where((p) =>
                      //           p.image.isNotEmpty && p.videoUrl.isEmpty).toList(),
                      //           isLoading: _isLoadingPosts,
                      //           error: _postsError,
                      //           onRetry: _loadPosts,
                      //           onPostTap: (post, index) =>
                      //               _navigateToSinglePost(
                      //                 context,
                      //                 post,
                      //                 index,
                      //                 _posts.where((p) =>
                      //                 p.image.isNotEmpty && p.videoUrl.isEmpty).toList(),
                      //               ),
                      //           scrollController: _scrollController,
                      //         ),
                      //
                      //         /// 3️⃣ AUDIO
                      //         _ProfileGalleryGrid(
                      //           posts: _posts.where((p) =>
                      //           p.songImage != null &&
                      //               p.songImage!.startsWith('#')).toList(),
                      //           isLoading: _isLoadingPosts,
                      //           error: _postsError,
                      //           onRetry: _loadPosts,
                      //           onPostTap: (post, index) =>
                      //               _navigateToSinglePost(
                      //                 context,
                      //                 post,
                      //                 index,
                      //                 _posts.where((p) =>
                      //                 p.songImage != null &&
                      //                     p.songImage!.startsWith('#')).toList(),
                      //               ),
                      //           scrollController: _scrollController,
                      //         ),
                      //
                      //         /// 4️⃣ LIVE
                      //         _RoomGrid(
                      //           rooms: _rooms,
                      //           isLoading: _isLoadingRooms,
                      //           error: _roomsError,
                      //           onRetry: _loadRooms,
                      //         ),
                      //
                      //         /// 5️⃣ PRIVATE
                      //         _ProfileGalleryGrid(
                      //           posts: _posts.where((p) => p.isVisibility == false).toList(),
                      //           isLoading: _isLoadingPosts,
                      //           error: _postsError,
                      //           onRetry: _loadPosts,
                      //           onPostTap: (post, index) =>
                      //               _navigateToSinglePost(
                      //                 context,
                      //                 post,
                      //                 index,
                      //                 _posts.where((p) => p.isVisibility == false).toList(),
                      //               ),
                      //           scrollController: _scrollController,
                      //         ),
                      //
                      //         _ProfileGalleryGrid(
                      //           posts: _savedReels,
                      //           isLoading: _isLoadingSavedReels,
                      //           error: _savedReelsError,
                      //           onRetry: _loadSavedReels,
                      //           onPostTap: (post, index) =>
                      //               _navigateToSinglePost(
                      //                 context,
                      //                 post,
                      //                 index,
                      //                 _savedReels,
                      //               ),
                      //           scrollController: _scrollController,
                      //         ),
                      //
                      //         // CustomScrollView(
                      //         //   // controller: _scrollController,
                      //         //   slivers: [
                      //         //
                      //         //     /// 🔥 SAVED REELS
                      //         //     // SliverPadding(
                      //         //     //   padding: EdgeInsets.all(4),
                      //         //     //   sliver: SliverGrid(
                      //         //     //     delegate: SliverChildBuilderDelegate(
                      //         //     //           (context, index) {
                      //         //     //         final post = _savedReels[index];
                      //         //     //
                      //         //     //         return GestureDetector(
                      //         //     //           onTap: () => _navigateToSinglePost(
                      //         //     //               context, post, index, _savedReels),
                      //         //     //           child: Image.network(
                      //         //     //             post.image.isNotEmpty ? post.image.first : '',
                      //         //     //             fit: BoxFit.cover,
                      //         //     //           ),
                      //         //     //         );
                      //         //     //       },
                      //         //     //       childCount: _savedReels.length,
                      //         //     //     ),
                      //         //     //     gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      //         //     //       crossAxisCount: 3,
                      //         //     //       crossAxisSpacing: 4,
                      //         //     //       mainAxisSpacing: 4,
                      //         //     //       childAspectRatio: 0.7,
                      //         //     //     ),
                      //         //     //   ),
                      //         //     // ),
                      //         //     _ProfileGalleryGrid(
                      //         //       posts: _savedReels,
                      //         //       isLoading: _isLoadingSavedReels,
                      //         //       error: _savedReelsError,
                      //         //       onRetry: _loadSavedReels,
                      //         //       onPostTap: (post, index) =>
                      //         //           _navigateToSinglePost(
                      //         //             context,
                      //         //             post,
                      //         //             index,
                      //         //             _savedReels,
                      //         //           ),
                      //         //       scrollController: _scrollController,
                      //         //     ),
                      //         //     /// 🔥 TITLE
                      //         //     if (_savedTemplates.isNotEmpty)
                      //         //       SliverToBoxAdapter(
                      //         //         child: Padding(
                      //         //           padding: EdgeInsets.symmetric(vertical: 10.h),
                      //         //           child: Text(
                      //         //             "Saved Templates",
                      //         //             style: TextStyle(color: Colors.white, fontSize: 16.sp),
                      //         //           ),
                      //         //         ),
                      //         //       ),
                      //         //
                      //         //     /// 🔥 LOADING
                      //         //     // if (_isLoadingSavedTemplates)
                      //         //     //   SliverToBoxAdapter(
                      //         //     //     child: Center(child: CircularProgressIndicator()),
                      //         //     //   ),
                      //         //
                      //         //     /// 🔥 EMPTY
                      //         //     if (!_isLoadingSavedTemplates && _savedTemplates.isEmpty)
                      //         //       SliverToBoxAdapter(
                      //         //         child: Padding(
                      //         //           padding: EdgeInsets.all(20),
                      //         //           child: Center(
                      //         //             child: Text(
                      //         //               "No Saved Templates",
                      //         //               style: TextStyle(color: Colors.white),
                      //         //             ),
                      //         //           ),
                      //         //         ),
                      //         //       ),
                      //         //
                      //         //     /// 🔥 TEMPLATE GRID
                      //         //     SliverPadding(
                      //         //       padding: EdgeInsets.all(4),
                      //         //       sliver: SliverGrid(
                      //         //         delegate: SliverChildBuilderDelegate(
                      //         //               (context, index) {
                      //         //             final template = _savedTemplates[index];
                      //         //
                      //         //             return GestureDetector(
                      //         //               onTap: () {
                      //         //                 print("🚀 OPEN TEMPLATE: ${template.templateId}");
                      //         //               },
                      //         //               child: ClipRRect(
                      //         //                 borderRadius: BorderRadius.circular(10),
                      //         //                 child: Image.network(
                      //         //                   template.previewImage,
                      //         //                   fit: BoxFit.cover,
                      //         //                 ),
                      //         //               ),
                      //         //             );
                      //         //           },
                      //         //           childCount: _savedTemplates.length,
                      //         //         ),
                      //         //         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      //         //           crossAxisCount: 3,
                      //         //           crossAxisSpacing: 4,
                      //         //           mainAxisSpacing: 4,
                      //         //           childAspectRatio: 0.7,
                      //         //         ),
                      //         //       ),
                      //         //     ),
                      //         //   ],
                      //         // ),
                      //
                      //
                      //         /// 7️⃣ DRAFT
                      //         _DraftGalleryGrid(
                      //           drafts: _drafts,
                      //           isLoading: _isLoadingDrafts,
                      //           error: _draftsError,
                      //           onRetry: _loadDrafts,
                      //           onDraftTap: (draft) =>
                      //               _showDraftOptionsBottomSheet(context, draft),
                      //         ),
                      //
                      //         /// 8️⃣ REPOST
                      //         _ProfileGalleryGrid(
                      //           posts: _posts.where((p) => p.isVisibility == false).toList(),
                      //           isLoading: _isLoadingPosts,
                      //           error: _postsError,
                      //           onRetry: _loadPosts,
                      //           onPostTap: (post, index) =>
                      //               _navigateToSinglePost(
                      //                 context,
                      //                 post,
                      //                 index,
                      //                 _posts.where((p) => p.isVisibility == false).toList(),
                      //               ),
                      //           scrollController: _scrollController,
                      //         ),
                      //       ],
                      //     )
                      // )

                      // SizedBox(
                      //   // height: 200,
                      //   height: getDynamicGridHeight(
                      //     itemCount: privatePosts.length,
                      //     screenWidth: screenWidth,
                      //   ),
                      //   child: TabBarView(
                      //     controller: _tabController,
                      //     physics: const NeverScrollableScrollPhysics(),
                      //     children: [
                      //
                      //       /// 1️⃣ VIDEO
                      //       SizedBox(
                      //         height: getDynamicGridHeight(
                      //           itemCount: videoPosts.length,
                      //           screenWidth: screenWidth,
                      //         ),
                      //         child: _ProfileGalleryGrid(
                      //           posts: videoPosts,
                      //           isLoading: _isLoadingPosts,
                      //           error: _postsError,
                      //           onRetry: _loadPosts,
                      //           onPostTap: (post, index) =>
                      //               _navigateToSinglePost(context, post, index, videoPosts),
                      //         ),
                      //       ),
                      //
                      //       /// 2️⃣ IMAGES
                      //       SizedBox(
                      //         height: getDynamicGridHeight(
                      //           itemCount: imagePosts.length,
                      //           screenWidth: screenWidth,
                      //         ),
                      //         child: _ProfileGalleryGrid(
                      //           posts: imagePosts,
                      //           isLoading: _isLoadingPosts,
                      //           error: _postsError,
                      //           onRetry: _loadPosts,
                      //           onPostTap: (post, index) =>
                      //               _navigateToSinglePost(context, post, index, imagePosts),
                      //         ),
                      //       ),
                      //
                      //       /// 3️⃣ AUDIO
                      //       SizedBox(
                      //         height: getDynamicGridHeight(
                      //           itemCount: audioPosts.length,
                      //           screenWidth: screenWidth,
                      //         ),
                      //         child: _ProfileGalleryGrid(
                      //           posts: audioPosts,
                      //           isLoading: _isLoadingPosts,
                      //           error: _postsError,
                      //           onRetry: _loadPosts,
                      //           onPostTap: (post, index) =>
                      //               _navigateToSinglePost(context, post, index, audioPosts),
                      //         ),
                      //       ),
                      //
                      //       /// 4️⃣ LIVE (no height needed)
                      //       _RoomGrid(
                      //         rooms: _rooms,
                      //         isLoading: _isLoadingRooms,
                      //         error: _roomsError,
                      //         onRetry: _loadRooms,
                      //       ),
                      //
                      //       /// 5️⃣ PRIVATE
                      //       SizedBox(
                      //         height: getDynamicGridHeight(
                      //           itemCount: privatePosts.length,
                      //           screenWidth: screenWidth,
                      //         ),
                      //         child: _ProfileGalleryGrid(
                      //           posts: privatePosts,
                      //           isLoading: _isLoadingPosts,
                      //           error: _postsError,
                      //           onRetry: _loadPosts,
                      //           onPostTap: (post, index) =>
                      //               _navigateToSinglePost(context, post, index, privatePosts),
                      //         ),
                      //       ),
                      //
                      //       /// 6️⃣ SAVED
                      //       SizedBox(
                      //         height: getDynamicGridHeight(
                      //           itemCount: _savedReels.length,
                      //           screenWidth: screenWidth,
                      //         ),
                      //         child: _ProfileGalleryGrid(
                      //           posts: _savedReels,
                      //           isLoading: _isLoadingSavedReels,
                      //           error: _savedReelsError,
                      //           onRetry: _loadSavedReels,
                      //           onPostTap: (post, index) =>
                      //               _navigateToSinglePost(context, post, index, _savedReels),
                      //         ),
                      //       ),
                      //
                      //       /// 7️⃣ DRAFT
                      //       _DraftGalleryGrid(
                      //         drafts: _drafts,
                      //         isLoading: _isLoadingDrafts,
                      //         error: _draftsError,
                      //         onRetry: _loadDrafts,
                      //         onDraftTap: (draft) =>
                      //             _showDraftOptionsBottomSheet(context, draft),
                      //       ),
                      //
                      //       /// 8️⃣ REPOST
                      //       SizedBox(
                      //         height: getDynamicGridHeight(
                      //           itemCount: privatePosts.length,
                      //           screenWidth: screenWidth,
                      //         ),
                      //         child: _ProfileGalleryGrid(
                      //           posts: privatePosts,
                      //           isLoading: _isLoadingPosts,
                      //           error: _postsError,
                      //           onRetry: _loadPosts,
                      //           onPostTap: (post, index) =>
                      //               _navigateToSinglePost(context, post, index, privatePosts),
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // )

                      // SizedBox(
                      //   height: getDynamicGridHeight(
                      //     itemCount: imagePosts.length,
                      //     screenWidth: screenWidth,
                      //   ),
                      //
                      //   child: TabBarView(
                      //     controller: _tabController,
                      //     physics: const NeverScrollableScrollPhysics(),
                      //     children: [
                      //
                      //       /// 1️⃣ VIDEO
                      //       _ProfileGalleryGrid(
                      //         posts: videoPosts,
                      //         isLoading: _isLoadingPosts,
                      //         error: _postsError,
                      //         onRetry: _loadPosts,
                      //         onPostTap: (post, index) =>
                      //             _navigateToSinglePost(context, post, index, videoPosts),
                      //       ),
                      //
                      //       /// 2️⃣ IMAGES
                      //       _ProfileGalleryGrid(
                      //         posts: imagePosts,
                      //         isLoading: _isLoadingPosts,
                      //         error: _postsError,
                      //         onRetry: _loadPosts,
                      //         onPostTap: (post, index) =>
                      //             _navigateToSinglePost(context, post, index, imagePosts),
                      //       ),
                      //
                      //       /// 3️⃣ AUDIO
                      //       _ProfileGalleryGrid(
                      //         posts: audioPosts,
                      //         isLoading: _isLoadingPosts,
                      //         error: _postsError,
                      //         onRetry: _loadPosts,
                      //         onPostTap: (post, index) =>
                      //             _navigateToSinglePost(context, post, index, audioPosts),
                      //       ),
                      //
                      //       /// 4️⃣ LIVE
                      //       _RoomGrid(
                      //         rooms: _rooms,
                      //         isLoading: _isLoadingRooms,
                      //         error: _roomsError,
                      //         onRetry: _loadRooms,
                      //       ),
                      //
                      //       /// 5️⃣ PRIVATE
                      //       _ProfileGalleryGrid(
                      //         posts: privatePosts,
                      //         isLoading: _isLoadingPosts,
                      //         error: _postsError,
                      //         onRetry: _loadPosts,
                      //         onPostTap: (post, index) =>
                      //             _navigateToSinglePost(context, post, index, privatePosts),
                      //       ),
                      //
                      //       /// 6️⃣ SAVED
                      //       _ProfileGalleryGrid(
                      //         posts: _savedReels,
                      //         isLoading: _isLoadingSavedReels,
                      //         error: _savedReelsError,
                      //         onRetry: _loadSavedReels,
                      //         onPostTap: (post, index) =>
                      //             _navigateToSinglePost(context, post, index, _savedReels),
                      //       ),
                      //
                      //       /// 7️⃣ DRAFT
                      //       _DraftGalleryGrid(
                      //         drafts: _drafts,
                      //         isLoading: _isLoadingDrafts,
                      //         error: _draftsError,
                      //         onRetry: _loadDrafts,
                      //         onDraftTap: (draft) =>
                      //             _showDraftOptionsBottomSheet(context, draft),
                      //       ),
                      //
                      //       /// 8️⃣ REPOST
                      //       _ProfileGalleryGrid(
                      //         posts: privatePosts,
                      //         isLoading: _isLoadingPosts,
                      //         error: _postsError,
                      //         onRetry: _loadPosts,
                      //         onPostTap: (post, index) =>
                      //             _navigateToSinglePost(context, post, index, privatePosts),
                      //       ),
                      //     ],
                      //   ),
                      // )

                      AnimatedBuilder(
                        animation: _tabController,
                        builder: (context, child) {

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,

                            height: getCurrentTabHeight(screenWidth),

                            child: TabBarView(
                              controller: _tabController,
                              physics: const NeverScrollableScrollPhysics(),
                              children: [

                                /// 1️⃣ VIDEO
                                _ProfileGalleryGrid(
                                  posts: videoPosts,
                                  isLoading: _isLoadingPosts,
                                  error: _postsError,
                                  onRetry: _loadPosts,
                                  onPostTap: (post, index) =>
                                      _navigateToSinglePost(
                                          context,
                                          post,
                                          index,
                                          videoPosts),
                                ),

                                /// 2️⃣ IMAGES
                                _ProfileGalleryGrid(
                                  posts: imagePosts,
                                  isLoading: _isLoadingPosts,
                                  error: _postsError,
                                  onRetry: _loadPosts,
                                  onPostTap: (post, index) =>
                                      _navigateToSinglePost(
                                          context,
                                          post,
                                          index,
                                          imagePosts),
                                ),

                                /// 3️⃣ AUDIO
                                _ProfileGalleryGrid(
                                  posts: audioPosts,
                                  isLoading: _isLoadingPosts,
                                  error: _postsError,
                                  onRetry: _loadPosts,
                                  onPostTap: (post, index) =>
                                      _navigateToSinglePost(
                                          context,
                                          post,
                                          index,
                                          audioPosts),
                                ),

                                /// 4️⃣ LIVE
                                _RoomGrid(
                                  rooms: _rooms,
                                  isLoading: _isLoadingRooms,
                                  error: _roomsError,
                                  onRetry: _loadRooms,
                                ),

                                /// 5️⃣ PRIVATE
                                _ProfileGalleryGrid(
                                  posts: privatePosts,
                                  isLoading: _isLoadingPosts,
                                  error: _postsError,
                                  onRetry: _loadPosts,
                                  onPostTap: (post, index) =>
                                      _navigateToSinglePost(
                                          context,
                                          post,
                                          index,
                                          privatePosts),
                                ),

                                /// 6️⃣ SAVED
                                _ProfileGalleryGrid(
                                  posts: _savedReels,
                                  isLoading: _isLoadingSavedReels,
                                  error: _savedReelsError,
                                  onRetry: _loadSavedReels,
                                  onPostTap: (post, index) =>
                                      _navigateToSinglePost(
                                          context,
                                          post,
                                          index,
                                          _savedReels),
                                ),

                                /// 7️⃣ DRAFT
                                _DraftGalleryGrid(
                                  drafts: _drafts,
                                  isLoading: _isLoadingDrafts,
                                  error: _draftsError,
                                  onRetry: _loadDrafts,
                                  onDraftTap: (draft) =>
                                      _showDraftOptionsBottomSheet(
                                          context,
                                          draft),
                                ),

                                /// 8️⃣ REPOST
                                _ProfileGalleryGrid(
                                  posts: privatePosts,
                                  isLoading: _isLoadingPosts,
                                  error: _postsError,
                                  onRetry: _loadPosts,
                                  onPostTap: (post, index) =>
                                      _navigateToSinglePost(
                                          context,
                                          post,
                                          index,
                                          privatePosts),
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    ],
                  ),
                ),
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

// class _BecomeInfluencerButton extends StatelessWidget {
//   const _BecomeInfluencerButton({required this.onTap});
//
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final localizations = AppLocalizations.of(context)!;
//     final label =
//         localizations.translate('socialProfileBecomeInfluencer') ??
//         'Become an influencer';
//
//     // Figma: 9,441/10,000 progress, progress bar with dots
//     const int currentFollowers = 9441;
//     const int targetFollowers = 10000;
//     final double progress = currentFollowers / targetFollowers;
//
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: double.infinity,
//         padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
//         decoration: BoxDecoration(
//           gradient: const LinearGradient(
//             colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
//           ),
//           borderRadius: BorderRadius.circular(10.r),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               label,
//               style: AppTypography.bodyMedium.copyWith(
//                 fontSize: 14.sp,
//                 color: Colors.white,
//                 fontWeight: FontWeight.w500,
//                 letterSpacing: 0.2,
//               ),
//             ),
//             SizedBox(height: 5.h),
//             Text(
//               '9,441/10,000',
//               style: AppTypography.bodyMedium.copyWith(
//                 fontSize: 12.sp,
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             SizedBox(height: 5.h),
//             _ProgressDotsBar(progress: progress),
//             SizedBox(height: 5.h),
//             Text(
//               'Gain more followers to unlock creator tools. You need ${targetFollowers - currentFollowers} more followers.',
//               textAlign: TextAlign.center,
//               style: AppTypography.bodySmall.copyWith(
//                 fontSize: 8.sp,
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//                 letterSpacing: 0.2,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _ProgressDotsBar extends StatelessWidget {
//   const _ProgressDotsBar({required this.progress});
//
//   final double progress;
//
//   @override
//   Widget build(BuildContext context) {
//     const int totalDots = 24;
//     final int filledDots = (progress * totalDots).round().clamp(0, totalDots);
//
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: List.generate(totalDots, (index) {
//         final isFilled = index < filledDots;
//         return Container(
//           width: 7.w,
//           height: 14.h,
//           margin: EdgeInsets.symmetric(horizontal: 1.w),
//           decoration: BoxDecoration(
//             color: isFilled
//                 ? Colors.white.withOpacity(0.7)
//                 : Colors.white.withOpacity(0.1),
//           ),
//         );
//       }),
//     );
//   }
// }

// class _BecomeInfluencerButton extends StatelessWidget {
//   const _BecomeInfluencerButton({required this.onTap,required this.followersCount});
//
//   final VoidCallback onTap;
//   final int followersCount;
//
//   static const int targetFollowers = 10000;
//
//   @override
//   Widget build(BuildContext context) {
//     // const int currentFollowers = 9999;
//     // const int targetFollowers = 10000;
//     //
//     // final double progress = currentFollowers / targetFollowers;
//
//     /// 🔥 SAFE CALCULATIONS
//     final int currentFollowers = followersCount;
//     final int remaining =
//     (targetFollowers - currentFollowers).clamp(0, targetFollowers);
//
//     final double progress =
//     (currentFollowers / targetFollowers).clamp(0.0, 1.0);
//
//
//     return Column(
//       children: [
//         /// 🔥 SMALL CENTER BUTTON
//         // GestureDetector(
//         //   onTap: onTap,
//         //   child: Container(
//         //     padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
//         //     decoration: BoxDecoration(
//         //       gradient: const LinearGradient(
//         //         colors: [
//         //           Color(0xFF4FACFE), // blue
//         //           Color(0xFFB721FF), // purple
//         //         ],
//         //       ),
//         //       borderRadius: BorderRadius.circular( 12.r),
//         //     ),
//         //     child: Text(
//         //       "Become an influencer",
//         //       style: TextStyle(
//         //         color: Colors.white,
//         //         fontSize: 13.sp,
//         //         fontWeight: FontWeight.w600,
//         //       ),
//         //     ),
//         //   ),
//         // ),
//         //
//         // SizedBox(height: 12.h),
//
//         /// 🔥 PROGRESS WITH NUMBERS
//         Row(
//           children: [
//             Text(
//               "9,999",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 12.sp,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//
//             SizedBox(width: 8.w),
//
//             /// 🔥 GRADIENT LINE
//             Expanded(
//               child: Stack(
//                 children: [
//                   /// Background line
//                   Container(
//                     height: 6.h,
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.15),
//                       borderRadius: BorderRadius.circular(10.r),
//                     ),
//                   ),
//
//                   /// Progress line
//                   FractionallySizedBox(
//                     widthFactor: progress,
//                     child: Container(
//                       height: 6.h,
//                       decoration: BoxDecoration(
//                         gradient: const LinearGradient(
//                           colors: [
//                             Color(0xFF4FACFE),
//                             Color(0xFFB721FF),
//                           ],
//                         ),
//                         borderRadius: BorderRadius.circular(10.r),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             SizedBox(width: 8.w),
//
//             Text(
//               "10,000",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 12.sp,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ),
//
//         SizedBox(height: 6.h),
//
//         /// 🔥 HELPER TEXT
//         Text(
//           "Gain more followers to unlock creator tools. You need ${targetFollowers - currentFollowers} more followers.",
//           textAlign: TextAlign.center,maxLines: 1,
//           style: TextStyle(
//             color: Colors.white.withOpacity(0.7),
//             fontSize: 9.sp,
//             fontWeight: FontWeight.w500,
//             letterSpacing: 0.6
//           ),
//         ),
//       ],
//     );
//   }
// }

class _BecomeInfluencerButton extends StatelessWidget {
  const _BecomeInfluencerButton({
    required this.onTap,
    required this.followersCount,
  });

  final VoidCallback onTap;
  final int followersCount;

  static const int targetFollowers = 10000;

  @override
  Widget build(BuildContext context) {
    /// 🔥 SAFE CALCULATIONS
    final int currentFollowers = followersCount;
    final int remaining =
    (targetFollowers - currentFollowers).clamp(0, targetFollowers);

    final double progress =
    (currentFollowers / targetFollowers).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        /// 🔥 PROGRESS BAR WITH NUMBERS
        Row(
          children: [
            /// LEFT COUNT (CURRENT)
            Text(
              _formatNumber(currentFollowers),
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(width: 8.w),

            /// 🔥 PROGRESS BAR
            Expanded(
              child: Stack(
                children: [
                  /// BACKGROUND
                  Container(
                    height: 6.h,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),

                  /// 🔥 PROGRESS (DYNAMIC)
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      height: 6.h,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF4FACFE),
                            Color(0xFFB721FF),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: 8.w),

            /// RIGHT TARGET
            Text(
              _formatNumber(targetFollowers),
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),

        SizedBox(height: 6.h),

        /// 🔥 DYNAMIC TEXT
        Text(
          remaining == 0
              ? "🎉 You’ve unlocked creator tools!"
              : "Gain more followers to unlock creator tools. You need $remaining more followers.",
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 9.sp,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }

  /// 🔥 FORMAT LIKE 9,999
  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ",",
    );
  }
}
class _AlneedaStudioButton extends StatelessWidget {
  const _AlneedaStudioButton();

  @override
  Widget build(BuildContext context) {
    // Figma: Two pill buttons, Alneeda Studio (#ff467e), Allneeda Marketing Hub (#ff8f5a)
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Row(
          children: [
            Expanded(
              child: _SmallGradientPillButton(
                label: 'Alneeda Studio',
                icon: Icons.star_rounded,
                gradientColors: const [
                  Color(0xFF4FACFE),
                  Color(0xFF4FACFE)
                  // Color(0xFFFF467E),
                  // Color(0xFFFF467E),
                  // Color(0xFFFF9557)
                  // AppColors.dashboardPink,
                  // Color(0xFFFF6B4A),
                ],
                onTap: () => context.push(AppRoutes.allneedaStudio),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _SmallGradientPillButton(
                label: 'Allneeda Marketing Hub',
                icon: Icons.campaign_rounded,
                gradientColors: const [
                  // static const Color dashboardPink = Color(0xFFFF467E);
                  // static const Color dashboardOrange = Color(0xFFFF9557);
                  // Color(0xFFFF9557),
                  // Color(0xFFFF9557),
                  Color(0xFFB721FF), // purple
                  Color(0xFFB721FF), // purple


                ],
                /// Allneeda marketing hub
                // onTap: () => context.push(AppRoutes.allneedaMarketingHub),
                // TODO: Wire navigation when Allneeda Marketing Hub screen is available
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// class _SmallGradientPillButton extends StatelessWidget {
//   const _SmallGradientPillButton({
//     required this.label,
//     this.icon,
//     this.gradientColors,
//     this.onTap,
//   });
//
//   final String label;
//   final IconData? icon;
//   final List<Color>? gradientColors;
//   final VoidCallback? onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     final colors =
//         gradientColors ?? [AppColors.dashboardPink, AppColors.dashboardOrange];
//
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(colors: colors),
//           borderRadius: BorderRadius.circular(100.r),
//         ),
//         alignment: Alignment.center,
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             if (icon != null) ...[
//               Icon(icon, size: 16.w, color: Colors.white),
//               SizedBox(width: 5.w),
//             ],
//             Flexible(
//               child: Text(
//                 label,
//                 textAlign: TextAlign.center,
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//                 style: AppTypography.bodyMedium.copyWith(
//                   fontSize: 12.sp,
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

class _SmallGradientPillButton extends StatelessWidget {
  const _SmallGradientPillButton({
    required this.label,
    required this.icon,
    required this.gradientColors,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 12.w,
          vertical: 5.h, // 🔥 THODA PATLA
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: gradientColors),
          borderRadius: BorderRadius.circular(30.r), // keep same pill
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14.w, color: Colors.white), // 🔥 slightly smaller
            SizedBox(width: 6.w),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.sp, // 🔥 slightly smaller
                  fontWeight: FontWeight.w600,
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
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _RoundIconButton(
          // svgPath: 'assets/images/social/wallet.svg',
          imagePath: 'assets/images/social/wallet.png',
          onTap: () => context.push(AppRoutes.socialEarningsSummary),
        ),
        SizedBox(width: 12.w),

        _RoundIconButton(
          // icon: Icons.share,
          imagePath: 'assets/icons/social/share.png',
          // onTap: () => Share.share(
          //   'Check out ${profileName.isNotEmpty ? profileName : 'my profile'} on Mr Amani!',
          // ),
          // onTap: () {
          //   context.push(AppRoutes.socialInviteRefer);
          //   // final shareText =
          //   //     'Check out $name on Mr Amani!${bio != null && bio!.isNotEmpty ? '\n\n$bio' : ''}';
          //   // Share.share(shareText);
          //
          // },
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
                // 'thumbnailUrl': profileImagePath.isNotEmpty
                //     ? profileImagePath
                //     : null,
              },
            );
          },
        ),
        SizedBox(width: 12.w),


        // Order from left: wallet (4th from right), share (3rd from right), QR (2nd from right), settings (1st from right)
        // if (isInfluencer) ...[
        //   _RoundIconButton(
        //     // svgPath: 'assets/images/social/wallet.svg',
        //     imagePath: 'assets/images/social/wallet.png',
        //     onTap: () => context.push(AppRoutes.socialEarningsSummary),
        //   ),
        //   SizedBox(width: 12.w),
        // ],
        _RoundIconButton(
          imagePath: 'assets/images/social/stash_link-solid.png',
          // onTap: () => Share.share(
          //   'Check out ${profileName.isNotEmpty ? profileName : 'my profile'} on Mr Amani!',
          // ),
          onTap: () {
            context.push(
              AppRoutes.socialConnectPage,
            );
          },
        ),
        SizedBox(width: 12.w),
        _RoundIconButton(
          icon: Icons.qr_code_2,
          onTap: () => SocialQrCodeDialog.show(context),
        ),
        SizedBox(width: 12.w),
        _RoundIconButton(
          icon: Icons.settings_outlined,
          onTap: () => context.push(AppRoutes.socialProfileSettings),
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
        height: 51.w,
        width: 51.w,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14.r),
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

// class _ProfileOverviewSection extends StatelessWidget {
//   const _ProfileOverviewSection({
//     this.profileImagePath,
//     this.firstName,
//     this.lastName,
//     required this.name,
//     this.bio,
//     this.persona,
//     required this.editLabel,
//     required this.shareLabel,
//     this.onEditTap,
//     this.onShareTap,
//     this.isInfluencer = false,
//     required this.profileProvider,
//
//   });
//
//   final String? profileImagePath;
//   final String? firstName;
//   final String? lastName;
//   final String name;
//   final String? bio;
//   final String? persona;
//   final String editLabel;
//   final String shareLabel;
//   final VoidCallback? onEditTap;
//   final VoidCallback? onShareTap;
//   final bool isInfluencer;
//   final ProfileProvider profileProvider;
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Expanded(
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // GestureDetector(
//               //   // onTap: onEditTap,
//               //   child: UserInitialsAvatar(
//               //     firstName: "",
//               //     lastName: "",
//               //     size: 60.w,
//               //     imageUrl: profileImagePath != null &&
//               //         profileImagePath!.isNotEmpty &&
//               //         profileImagePath!.startsWith('http')
//               //         ? profileImagePath
//               //         : null,
//               //   ),
//               // ),
//
//               // GestureDetector(
//               //   // onTap: onEditTap,
//               //   child: UserInitialsAvatar(
//               //     firstName: firstName,
//               //     lastName: lastName,
//               //     size: 60.w,
//               //     imageUrl: profileImagePath != null &&
//               //             profileImagePath!.isNotEmpty &&
//               //             profileImagePath!.startsWith('http')
//               //         ? profileImagePath
//               //         : null,
//               //   ),
//               // ),
//               GestureDetector(
//                 onTap: () {
//                   if (profileImagePath != null &&
//                       profileImagePath!.isNotEmpty &&
//                       profileImagePath!.startsWith('http')) {
//                     Navigator.push(
//                       context,
//                       PageRouteBuilder(
//                         opaque: false,
//                         pageBuilder: (_, __, ___) => FullImageView(
//                           imageUrl: profileImagePath!,
//                           firstName: firstName,
//                           lastName: lastName,
//                         ),
//                       ),
//                     );
//                   }
//                 },
//                 child: UserInitialsAvatar(
//                   firstName: firstName,
//                   lastName: lastName,
//                   size: 60.w,
//                   imageUrl: profileImagePath,
//                 ),
//               ),
//               SizedBox(width: 16.w),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     if (name.isNotEmpty)
//                       Text(
//                         name,
//                         style: AppTypography.h3.copyWith(
//                           fontSize: 18.sp,
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     if (bio != null && bio!.isNotEmpty) ...[
//                       // Text(
//                       //   bio!,
//                       //   style: AppTypography.bodySmall.copyWith(
//                       //     fontSize: 12.sp,
//                       //     color: const Color(0xFF696969),
//                       //     height: 1.4,
//                       //   ),
//                       // ),
//
//                       // Text(
//                       //   bio!.length > 80 ? '${bio!.substring(0, 80)}...' : bio!,
//                       //   maxLines: 2,
//                       //   overflow: TextOverflow.ellipsis,
//                       //   style: AppTypography.bodySmall.copyWith(
//                       //     fontSize: 12.sp,
//                       //     color: const Color(0xFF696969),
//                       //     height: 1.4,
//                       //   ),
//                       // ),
//                       _ExpandableBio(bio: bio),
//                     ],
//                     if (persona != null && persona!.isNotEmpty) ...[
//                       SizedBox(height: 4.h),
//                       Text(
//                         persona!,
//                         style: AppTypography.bodySmall.copyWith(
//                           fontSize: 12.sp,
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ],
//                       SizedBox(height: 2.h),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           isInfluencer ?ShaderMask(
//                             shaderCallback: (bounds) => const LinearGradient(
//                               colors: [
//                                 AppColors.dashboardPink,
//                                 AppColors.dashboardOrange,
//                               ],
//                             ).createShader(bounds),
//                             child: Text(
//                               'Total Earn: \$29.200',
//                               style: AppTypography.bodySmall.copyWith(
//                                 fontSize: 11.sp,
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ):SizedBox.shrink(),
//                           // _BecomeInfluencerButton(
//                           //   onTap: () async {
//                           //     await context.push(AppRoutes.socialBecomeCreator);
//                           //     // Reload profile when returning to get updated influencer status
//                           //     profileProvider.loadProfile(forceRefresh: true);
//                           //   },
//                           // ),
//
//                           // Padding(
//                           //   padding: const EdgeInsets.only(right: 8.0,bottom: 5),
//                           //   child: GestureDetector(
//                           //     onTap: () async {
//                           //       await context.push(AppRoutes.socialBecomeCreator);
//                           //       profileProvider.loadProfile(forceRefresh: true);
//                           //     },
//                           //     child: Container(
//                           //       height: 36.w, // 👈 SMALL size (important)
//                           //       width: 36.w,
//                           //       decoration: BoxDecoration(
//                           //         gradient: const LinearGradient(
//                           //           colors: [
//                           //             AppColors.dashboardPink,
//                           //             AppColors.dashboardOrange,
//                           //           ],
//                           //         ),
//                           //         shape: BoxShape.circle,
//                           //         boxShadow: [
//                           //           BoxShadow(
//                           //             color: AppColors.dashboardPink.withOpacity(0.4),
//                           //             blurRadius: 8,
//                           //           ),
//                           //         ],
//                           //       ),
//                           //       child: Center(
//                           //         child: Icon(
//                           //           Icons.auto_awesome, // 🔥 influencer icon
//                           //           color: Colors.white,
//                           //           size: 28.w,
//                           //         ),
//                           //       ),
//                           //     ),
//                           //   ),
//                           // ),
//
//                           // _ProfileMiniButton(
//                           //   label: shareLabel,
//                           //   backgroundColor: Colors.white.withOpacity(0.06),
//                           //   textColor: Colors.white,
//                           //   // onTap: onShareTap,
//                           //   onTap: () {
//                           //     print("tapped Profile share button");
//                           //   },
//                           // ),
//                         ],
//                       ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//         // SizedBox(width: 14.w),
//         // SizedBox(
//         //   width: 100.w,
//         //   child: Column(
//         //     crossAxisAlignment: CrossAxisAlignment.stretch,
//         //     children: [
//         //       // _ProfileMiniButton(
//         //       //   label: editLabel,
//         //       //   backgroundColor: const Color(0xFF880084),
//         //       //   onTap: onEditTap,
//         //       // ),
//         //       SizedBox(height: 6.h),
//         //       _ProfileMiniButton(
//         //         label: shareLabel,
//         //         backgroundColor: Colors.white.withOpacity(0.06),
//         //         textColor: Colors.white,
//         //         // onTap: onShareTap,
//         //         onTap: () {
//         //           print("tapped Profile share button");
//         //         },
//         //       ),
//         //     ],
//         //   ),
//         // ),
//       ],
//     );
//   }
// }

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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// PROFILE IMAGE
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
                  size: 60.w,
                  imageUrl: profileImagePath,
                ),
              ),

              SizedBox(width: 16.w),

              /// RIGHT CONTENT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// 🔥 NAME + BUTTON (MAIN FIX)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        /// NAME
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.h3.copyWith(
                              fontSize: 18.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        /// 🔥 BUTTON RIGHT SIDE
                        /// if (userProfile?.influencer == null) ...[
                        if (!isInfluencer) ...[
                          // SizedBox(width: 8.w),
                          GestureDetector(
                            onTap: () async {
                              await context.push(AppRoutes.socialBecomeCreator);
                              profileProvider.loadProfile(forceRefresh: true);
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF4FACFE),
                                    Color(0xFFB721FF),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                "Become an\ninfluencer",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    /// BIO
                    if (bio != null && bio!.isNotEmpty)
                      _ExpandableBio(bio: bio),

                    /// PERSONA
                    if (persona != null && persona!.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        persona!,
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12.sp,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],

                    SizedBox(height: 2.h),

                    /// EARN ROW (NO CHANGE)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        isInfluencer
                            ? ShaderMask(
                          shaderCallback: (bounds) =>
                              const LinearGradient(
                                colors: [
                                  AppColors.dashboardPink,
                                  AppColors.dashboardOrange,
                                ],
                              ).createShader(bounds),
                          child: Text(
                            'Total Earn: \$29.200',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 11.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                            : const SizedBox.shrink(),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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

        /// 🔥 TEXT PAINTER FOR 2 LINES
        final textPainter = TextPainter(
          text: TextSpan(text: bio, style: style),
          maxLines: 2,
          textDirection: TextDirection.ltr,
        );

        textPainter.layout(maxWidth: maxWidth);

        final isOverflowing = textPainter.didExceedMaxLines;

        /// 🔥 FIND PERFECT CUT POSITION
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 6.h),

            /// 🔥 RICH TEXT WITH INLINE BUTTON
            GestureDetector(
              onTap: () {
                if (isOverflowing) {
                  setState(() {
                    isExpanded = !isExpanded;
                  });
                }
              },
              child: RichText(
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
    // Don't show stats row if no stats available
    if (stats.isEmpty) {
      return const SizedBox.shrink();
    }

    // Height for vertical dividers: spacing (22.h) + horizontal divider (1.w)
    final double dividerHeight = 50.h + 1.w;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (int index = 0; index < stats.length; index++) ...[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [_StatTile(stat: stats[index])],
                ),
              ),
              if (index < stats.length - 1)
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 10.w),
                  width: 1.w,
                  height: dividerHeight,
                  color: Colors.grey,
                ),
            ],
          ],
        ),
        Container(width: double.infinity, height: 1.w, color: Colors.grey),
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
            fontSize: 20.sp,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            stat.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(
              fontSize: 13.sp,
              color: const Color(0xFF696969),
            ),
          ),
        ),
        SizedBox(height: 6.h),
      ],
    );
  }
}

class _ProfileTabBar extends StatelessWidget {
  const _ProfileTabBar({required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return TabBar(
      controller: controller,
      isScrollable: true,
      padding: EdgeInsets.zero,
      tabAlignment: TabAlignment.start,
      indicator: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.dashboardPink,
            width: 3.w,
          ),
        ),
      ),
      indicatorSize: TabBarIndicatorSize.label,
      labelPadding: EdgeInsets.symmetric(horizontal: 10.w),
      labelColor: Colors.white,
      indicatorColor: Colors.transparent,
      dividerColor: Colors.transparent,
      unselectedLabelColor: const Color(0xFF696969),
      labelStyle: AppTypography.bodyMedium.copyWith(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: AppTypography.bodyMedium.copyWith(
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
      ),
      tabs: [
            // _TabLabel(
            //   text:
            //       localizations.translate('socialProfileTabPosts') ??
            //       'Your Post',
            // ),
            const _TabLabel(text: 'Videos'),
            const _TabLabel(text: 'Images'),
            const _TabLabel(text: 'Audio'),
            const _TabLabel(text: 'LIVE'),
            const _TabLabel(text: 'Private'),
            _TabLabel(
              text: localizations.translate('socialProfileTabSaved') ?? 'Saved',
            ),
            _TabLabel(
              text:
                  localizations.translate('socialProfileTabDrafts') ?? 'Draft',
            ),
            const _TabLabel(text: 'Re-posts'),
          ],
        );
  }
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 13.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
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
    this.scrollController, // 👈 ADD

  });

  final List<ReelModel> posts;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRetry;
  final void Function(ReelModel post, int index)? onPostTap;
  final bool showFullCaption;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    // if (isLoading) {
    //   return const Center(
    //     child: ThemedLoader(),
    //   );
    // }
    if (isLoading) {
      return GridView.builder(
        // shrinkWrap: false, // ✅ MUST
        // physics: NeverScrollableScrollPhysics(), // ✅ MUST
        // controller: scrollController, // 👈 ADD THIS
        padding: EdgeInsets.zero,
        // shrinkWrap: false,
        primary: false,
        // physics: const AlwaysScrollableScrollPhysics(
        //   parent: BouncingScrollPhysics(),
        // ),
        shrinkWrap: true, // ✅ IMPORTANT
        physics: const NeverScrollableScrollPhysics(), // ✅ IMPORTANT
        controller: null, // ❌ remove scrollController
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 2.h,
          crossAxisSpacing: 2.w,
          childAspectRatio: 0.68,
        ),
        itemCount: 9, // show 9 shimmer tiles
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
      // return Center(
      //   child: Text(
      //     'No posts yet',
      //     style: AppTypography.bodyMedium.copyWith(
      //       color: Colors.white.withOpacity(0.6),
      //     ),
      //   ),
      // );
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: 40.h),
          child: Text(
            "No posts yet",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.zero,
      // shrinkWrap: false,                      // ✅ ADD
      // physics: NeverScrollableScrollPhysics(), // ✅ ADD
      // physics: AlwaysScrollableScrollPhysics(),

      primary: false,
      // physics: const AlwaysScrollableScrollPhysics(
      //   parent: BouncingScrollPhysics(),
      // ),
      shrinkWrap: true, // ✅ IMPORTANT
      physics: const NeverScrollableScrollPhysics(), // ✅ IMPORTANT
      controller: null, // ❌ remove scrollController
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        // mainAxisSpacing: 24.h,
        // crossAxisSpacing: 24.w,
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

        // Audio post: songImage is hex color - show audio icon, not thumbnail
        final isAudioPost =
            post.songImage != null &&
            post.songImage!.startsWith('#') &&
            post.songImage!.length >= 7;

        // Prefer API image/cover overlays for video posts.
        // Fall back to generated thumbnail only when we don't have a usable image.
        // bool isVideoUrl = false;
        // String? videoUrlForThumbnail;
        // if (!isAudioPost && post.videoUrl.isNotEmpty) {
        //   final hasOverlayImage =
        //       post.image.isNotEmpty && post.image.first.isNotEmpty;
        //   final coverLooksLikeVideo =
        //       post.coverImage.isNotEmpty && _isVideoUrl(post.coverImage);
        //
        //   if (coverLooksLikeVideo && hasOverlayImage) {
        //     imageUrl = post.image.first;
        //   } else if (imageUrl == null || _isVideoUrl(imageUrl)) {
        //     isVideoUrl = true;
        //     videoUrlForThumbnail = post.videoUrl.first;
        //     imageUrl = null;
        //   }
        // }

        bool isVideoUrl = false;
        String? videoUrlForThumbnail;

        /// ✅ VIDEO POSTS ONLY
        if (!isAudioPost && post.videoUrl.isNotEmpty) {

          /// If API already gives image/cover image
          /// then use image directly instead of thumbnail
          final hasImage =
              post.image.isNotEmpty &&
                  post.image.first.isNotEmpty;

          final hasCover =
              post.coverImage.isNotEmpty &&
                  !_isVideoUrl(post.coverImage);

          /// ✅ USE IMAGE/COVER FIRST
          if (hasCover) {
            imageUrl = post.coverImage;
          } else if (hasImage) {
            imageUrl = post.image.first;
          }

          /// ✅ ONLY GENERATE VIDEO THUMBNAIL
          /// when NO valid image exists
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

  Color? _parseHexColor(String? hex) {
    if (hex == null || !hex.startsWith('#') || hex.length < 7) return null;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return null;
    }
  }

  String _buildFullCaption(ReelModel post) {
    final parts = <String>[];
    if (post.title.isNotEmpty) parts.add(post.title);
    if (post.description.isNotEmpty) parts.add(post.description);
    if (post.caption != null && post.caption!.isNotEmpty) {
      parts.add(post.caption!);
    }
    return parts.join('\n\n');
  }

  String _buildVideoOverlayText(ReelModel post) {
    if (post.title.trim().isNotEmpty) return post.title.trim();
    if (post.caption != null && post.caption!.trim().isNotEmpty) {
      return post.caption!.trim();
    }
    if (post.description.trim().isNotEmpty) return post.description.trim();
    return '';
  }

  @override
  Widget build(BuildContext context) {
    // Determine if post has video or only images
    final hasVideo = post.videoUrl.isNotEmpty;
    final hasImage = post.image.isNotEmpty;
    final videoOverlayText = _buildVideoOverlayText(post);

    return GestureDetector(
      onTap: onTap,
      onLongPress: () {
        _showPostOptions(context, post);
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          color: Colors.white,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Main content (audio icon, video thumbnail, or image)
              if (isAudioPost)
                Container(
                  color: _parseHexColor(post.songImage) ?? Colors.grey.shade800,
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.mic_rounded,
                        size: 32.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                )
              else if (isVideoThumbnail && videoUrl != null)
                VideoThumbnailWidget(
                  videoUrl: videoUrl!,
                  fit: BoxFit.cover,
                  // placeholder: Container(
                  //   color: Colors.grey.withOpacity(0.3),
                  //   child: Center(
                  //     child: ThemedLoader(
                  //       strokeWidth: 2,
                  //     ),
                  //   ),
                  // ),
                  placeholder: const ShimmerPlaceholder(),
                  errorWidget: Container(
                    color: Colors.grey.withOpacity(0.3),
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.white.withOpacity(0.5),
                      size: 24.w,
                    ),
                  ),
                )
              else if (imageUrl != null)
                Image.network(
                  imageUrl!,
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
                  // loadingBuilder: (context, child, loadingProgress) {
                  //   if (loadingProgress == null) return child;
                  //   return Container(
                  //     color: Colors.grey.withOpacity(0.3),
                  //     child: Center(
                  //       child: ThemedLoader(
                  //         value: loadingProgress.expectedTotalBytes != null
                  //             ? loadingProgress.cumulativeBytesLoaded /
                  //                   loadingProgress.expectedTotalBytes!
                  //             : null,
                  //         strokeWidth: 2,
                  //       ),
                  //     ),
                  //   );
                  // },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const ShimmerPlaceholder(); // shimmer instead of loader
                  },

                )
              else
                Container(
                  color: Colors.grey.withOpacity(0.3),
                  child: Icon(
                    Icons.image,
                    color: Colors.white.withOpacity(0.5),
                    size: 24.w,
                  ),
                ),
              // Icon overlay to indicate video or image
              if (hasVideo || hasImage)
                Positioned(
                  top: 6.h,
                  right: 6.w,
                  child: Container(
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Icon(
                      hasVideo ? Icons.videocam : Icons.image,
                      color: Colors.white,
                      size: 14.w,
                    ),
                  ),
                ),
              // Full caption overlay for private video tab
              if (showFullCaption)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    constraints: BoxConstraints(maxHeight: 72.h),
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.8),
                        ],
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Text(
                        _buildFullCaption(post),
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 10.sp,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              if (!showFullCaption && hasVideo && videoOverlayText.isNotEmpty)
                Positioned(
                  left: 8.w,
                  right: 8.w,
                  bottom: 8.h,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.78),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      videoOverlayText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 11.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              /// 📌 PIN ICON
              if (post.pinVideo == true)
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.push_pin,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
  // void _showPostOptions(BuildContext context, ReelModel post) {
  //   final isPinned = post.pinVideo == true;
  //
  //   showModalBottomSheet(
  //     context: context,
  //     backgroundColor: Colors.black,
  //     shape: RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  //     ),
  //     builder: (_) {
  //       return SafeArea(
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //
  //             ListTile(
  //               leading: Icon(Icons.push_pin, color: Colors.white),
  //               title: Text(
  //                 isPinned ? "Unpin from profile" : "Pin to profile",
  //                 style: TextStyle(color: Colors.white),
  //               ),
  //               onTap: () {
  //                 Navigator.pop(context);
  //
  //                 /// 🔥 DIRECT API CALL
  //                 await provider.togglePinReel(post.realPostId ?? 0);
  //
  //                 // _togglePin(post);
  //               },
  //             ),
  //
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }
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
                // onTap: () async {
                //   Navigator.pop(context);
                //
                //   /// 🔥 DIRECT API CALL
                //   await provider.togglePinReel(post.realPostId ?? 0);
                // },
                  onTap: () async {
                    Navigator.pop(context);

                    if (post.realPostId == null) {
                      AppSnackbar.showError("Invalid post ID");
                      return;
                    }

                    debugPrint("👉 PIN CLICK: ${post.realPostId}");

                    final success = await provider.togglePinReel(post.realPostId!);

                    /// 🔥 AFTER SUCCESS → REFRESH POSTS
                    if (success) {
                      debugPrint("🔄 Calling refreshPostsIncremental after pin");

                      Future.microtask(() {
                        if (context.mounted) {
                          final state = context.findAncestorStateOfType<_SocialProfilePageState>();
                          state?._refreshPostsIncremental();
                        }
                      });
                    }
                  }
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

  @override
  Widget build(BuildContext context) {
    // if (isLoading) {
    //   return const Center(
    //     child: ThemedLoader(),
    //   );
    // }

    if (isLoading) {
      return GridView.builder(
        padding: EdgeInsets.zero,
        // shrinkWrap: false,
        primary: false,
        // physics: const AlwaysScrollableScrollPhysics(
        //   parent: BouncingScrollPhysics(),
        // ),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 2.h,
          crossAxisSpacing: 2.w,
          childAspectRatio: 0.68,
        ),
        itemCount: 9, // show 9 shimmer tiles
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
          child: Text(
            "No Live yet",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );

    }


    return GridView.builder(
      padding: EdgeInsets.zero,
      // shrinkWrap: false,
      primary: false,
      // physics: const AlwaysScrollableScrollPhysics(
      //   parent: BouncingScrollPhysics(),
      // ),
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
                    // loadingBuilder: (context, child, loadingProgress) {
                    //   if (loadingProgress == null) return child;
                    //   return Container(
                    //     color: Colors.grey.withOpacity(0.3),
                    //     child: Center(
                    //       child: ThemedLoader(
                    //         value: loadingProgress.expectedTotalBytes != null
                    //             ? loadingProgress.cumulativeBytesLoaded /
                    //                   loadingProgress.expectedTotalBytes!
                    //             : null,
                    //         strokeWidth: 2,
                    //       ),
                    //     ),
                    //   );
                    // },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const ShimmerPlaceholder(); // shimmer instead of loader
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

  @override
  Widget build(BuildContext context) {
    // if (isLoading) {
    //   return const Center(
    //     child: ThemedLoader(),
    //   );
    // }
    if (isLoading) {
      return GridView.builder(
        padding: EdgeInsets.zero,
        // shrinkWrap: false,
        primary: false,
        // physics: const AlwaysScrollableScrollPhysics(
        //   parent: BouncingScrollPhysics(),
        // ),
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 2.h,
          crossAxisSpacing: 2.w,
          childAspectRatio: 0.68,
        ),
        itemCount: 9, // show 9 shimmer tiles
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
      // return Text(
      //   'No drafts yet',
      //   style: AppTypography.bodyMedium.copyWith(
      //     color: Colors.white.withOpacity(0.6),
      //   ),
      // );
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.only(top: 40.h),
          child: Text(
            "No drafts yet",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );

    }

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: false,
      primary: false,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        // mainAxisSpacing: 18.h,
        // crossAxisSpacing: 18.w,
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
    final name =
    "${firstName ?? ''} ${lastName ?? ''}".trim();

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
                  )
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
        child: Container(
          color: Colors.grey.shade800,
        ),
      ),
    );
  }
}

class ShimmerPlaceholder extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const ShimmerPlaceholder({super.key, this.width, this.height, this.borderRadius});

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