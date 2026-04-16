import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/explore_detail_page.dart'
    show ExploreReelDetailDialog;
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/search_keywords_storage.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/reel_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/search_viewall_page.dart';
import 'package:provider/provider.dart';

import 'package:shimmer/shimmer.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

final Map<String, Uint8List> thumbnailCache = {};

class SocialSearchPage extends StatefulWidget {
  const SocialSearchPage({super.key});

  @override
  State<SocialSearchPage> createState() => _SocialSearchPageState();
}

class _SocialSearchPageState extends State<SocialSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;
  static const _debounceDuration = Duration(milliseconds: 400);
  List<String> _recentKeywords = [];
  bool _historyLoaded = false;

  // @override
  // void initState() {
  //   super.initState();
  //
  //   _debounceTimer = Timer(_debounceDuration, () {
  //     // if (mounted && query == _searchController.text.trim()) {
  //       SearchKeywordsStorage.addKeyword("");
  //       _loadRecentKeywords();
  //       context.read<SocialReelProvider>().loadSearchHomeData("");
  //     // }
  //   });
  //
  //   _searchController.addListener(_onSearchChanged);
  //   _loadRecentKeywords();
  //   // Load explore reels when empty (for default state)
  //   // WidgetsBinding.instance.addPostFrameCallback((_) {
  //   //   final provider = context.read<SocialReelProvider>();
  //   //   if (provider.exploreReels.isEmpty && _searchController.text.trim().isEmpty) {
  //   //     provider.loadExploreReels(page: 1, limit: 5);
  //   //   }
  //   // });
  // }

  @override
  void initState() {
    super.initState();

    // Page load pe direct API call (empty search)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SocialReelProvider>().loadSearchHomeData("");
    });

    _searchController.addListener(_onSearchChanged);
    _loadRecentKeywords();
  }

  Future<void> _loadRecentKeywords() async {
    final keywords = await SearchKeywordsStorage.getRecentKeywords();
    if (mounted) {
      setState(() {
        _recentKeywords = keywords;
        _historyLoaded = true;
      });
    }
  }

  // void _onSearchChanged() {
  //   _debounceTimer?.cancel();
  //   final query = _searchController.text.trim();
  //   if (query.isEmpty) {
  //     context.read<SocialReelProvider>().clearSearchResults();
  //     setState(() {});
  //     return;
  //   }
  //   _debounceTimer = Timer(_debounceDuration, () {
  //     if (mounted && query == _searchController.text.trim()) {
  //       SearchKeywordsStorage.addKeyword(query);
  //       _loadRecentKeywords();
  //       context.read<SocialReelProvider>().loadSearchHomeData(query);
  //     }
  //   });
  // }

  void _onSearchChanged() {
    _debounceTimer?.cancel();

    final query = _searchController.text.trim();

    _debounceTimer = Timer(_debounceDuration, () {
      if (!mounted) return;

      // ✅ Empty ho ya keyword ho — dono case me API call hogi
      context.read<SocialReelProvider>().loadSearchHomeData(query);

      // ✅ Sirf tab save karo jab empty na ho
      if (query.isNotEmpty) {
        SearchKeywordsStorage.addKeyword(query);
        _loadRecentKeywords();
      }
    });
  }
  // void _onHistoryTap(String keyword) {
  //   _searchController.text = keyword;
  //   _searchController.selection = TextSelection.collapsed(offset: keyword.length);
  //   context.read<SocialReelProvider>().loadSearchHomeData(keyword);
  // }

  void _onHistoryTap(String keyword) {
    _searchController.text = keyword;
    _searchController.selection =
        TextSelection.collapsed(offset: keyword.length);

    context.read<SocialReelProvider>().loadSearchHomeData(keyword);
  }
  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFF111111),
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0.h, 20.w, 0),
                sliver: SliverToBoxAdapter(
                  child: SearchHeader(controller: _searchController),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
                sliver: SliverToBoxAdapter(
                  child: Consumer<SocialReelProvider>(
                    builder: (context, provider, _) {
                      // if (provider.isLoadingSearch && _searchController.text.trim().isNotEmpty) {
                      // if (provider.isLoadingSearch) {
                      //   return Center(
                      //     child: Padding(
                      //       padding: EdgeInsets.symmetric(vertical: 100.h),
                      //       child: ThemedLoader(),
                      //     ),
                      //   );
                      // }
                      if (provider.isLoadingSearch) {
                        return const SearchShimmer(); // ✅ instead of loader
                      }

                      if (provider.searchError != null) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 40.h),
                          child: Center(
                            child: Text(
                              provider.searchError!.message ??
                                  'An error occurred',
                              style: AppTypography.bodyMedium.copyWith(
                                color: Colors.white70,
                                fontSize: 14.sp,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      final data = provider.searchResults;
                      final query = _searchController.text.trim();
                      ///for recent search keywords
                      // if (data == null && query.isEmpty) {
                      //   return _SearchEmptyState(
                      //     recentKeywords: _recentKeywords,
                      //     historyLoaded: _historyLoaded,
                      //     exploreReels: provider.exploreReels,
                      //     isLoadingExplore: provider.isLoadingExplore,
                      //     onHistoryTap: _onHistoryTap,
                      //     onClearHistory: () async {
                      //       await SearchKeywordsStorage.clearKeywords();
                      //       _loadRecentKeywords();
                      //     },
                      //   );
                      // }
                      if (query.isEmpty) {
                        return _SearchEmptyState(
                          recentKeywords: _recentKeywords,
                          historyLoaded: _historyLoaded,
                          exploreReels: provider.exploreReels,
                          isLoadingExplore: provider.isLoadingExplore,
                          onHistoryTap: _onHistoryTap,
                          onClearHistory: () async {
                            await SearchKeywordsStorage.clearKeywords();
                            _loadRecentKeywords();
                          },
                        );
                      }
                      // final hasAnyResults =
                      //     data != null &&
                      //     (data.videos.isNotEmpty ||
                      //         data.live.isNotEmpty ||
                      //         data.rooms.isNotEmpty ||
                      //         data.votes.isNotEmpty);
                      final hasAnyResults =
                          data != null &&
                              (data.videos.isNotEmpty ||
                                  data.live.isNotEmpty ||
                                  data.rooms.isNotEmpty ||
                                  data.votes.isNotEmpty ||
                                  (data.friends != null && data.friends.isNotEmpty)); // ✅ ADD THIS
                      if (data != null && !hasAnyResults) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 40.h),
                          child: Center(
                            child: Text(
                              'No results found for "$query"',
                              style: AppTypography.bodyMedium.copyWith(
                                color: Colors.white70,
                                fontSize: 14.sp,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
              Consumer<SocialReelProvider>(
                builder: (context, provider, _) {
                  final data = provider.searchResults;
                  final query = _searchController.text.trim();

                  // if (data == null || provider.isLoadingSearch) {
                  //   return const SliverToBoxAdapter(child: SizedBox.shrink());
                  // }
                  // if (data ==null||provider.isLoadingSearch) {
                  //   return const SliverToBoxAdapter(
                  //     child: SearchShimmer(),
                  //   );
                  // }
                  if (data ==null||provider.isLoadingSearch) {
                    return const SliverToBoxAdapter(
                      child: SizedBox.shrink(),
                    );
                  }
                  return SliverList(
                    delegate: SliverChildListDelegate([

                      if (query.isNotEmpty && data.friends.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: _SectionHeader(
                            title: 'Users',
                            onViewAllTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SearchViewAllPage(type: "friends"),
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 12.h),

                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          itemCount: data.friends.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            final user = data.friends[index];

                            final image = (user.userImage != null && user.userImage.isNotEmpty)
                                ? user.userImage
                                : "";

                            final name = "${user.firstName ?? ""} ${user.lastName ?? ""}";

                            return GestureDetector(
                              onTap: () {
                                // TODO: profile navigation (no impact)
                              },
                              child: Row(
                                children: [
                                  /// PROFILE IMAGE
                                  CircleAvatar(
                                    radius: 26.r,
                                    backgroundColor: const Color(0xFF2A2A2A),
                                    backgroundImage:
                                    image.isNotEmpty ? NetworkImage(image) : null,
                                    child: image.isEmpty
                                        ? Icon(Icons.person, color: Colors.white)
                                        : null,
                                  ),

                                  SizedBox(width: 12.w),

                                  /// NAME + BIO
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: AppTypography.bodyMedium.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14.sp,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          user.bio ?? "No bio",
                                          style: AppTypography.bodySmall.copyWith(
                                            color: Colors.white70,
                                            fontSize: 12.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  /// FOLLOW BUTTON (Instagram style)
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF880084),
                                      borderRadius: BorderRadius.circular(100.r),
                                    ),
                                    child: Text(
                                      'Follow',
                                      style: AppTypography.bodySmall.copyWith(
                                        color: Colors.white,
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            );
                          },
                        ),

                        SizedBox(height: 20.h),
                      ],
                      if (data.videos.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: _SectionHeader(
                              title: 'Videos',
                              // onViewAllTap: () => context.push(AppRoutes.socialExplore),
                            onViewAllTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SearchViewAllPage(type: "videos",),
                                ),
                              );
                            },
                            ),
                        ),
                        SizedBox(height: 11.h),
                        SizedBox(
                          height: 189.h,
                          child: ListView.separated(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),

                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: data.videos.length,
                            separatorBuilder: (_, __) => SizedBox(width: 8.w),
                            itemBuilder: (context, index) => _SearchVideoCard(
                              reel: data.videos[index],
                              // onTap: () => ExploreReelDetailDialog.show(
                              //   context,
                              //   reel: data.videos[index],
                              // ),
                              onTap: () => _navigateToSinglePost(
                                context,
                                data.videos[index],
                                index,
                                data.videos,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 18.h),
                      ],
                      if (data.live.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: _SectionHeader(
                              title: 'Live',
                              // onViewAllTap: () => context.push(AppRoutes.socialExplore),
                            onViewAllTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SearchViewAllPage(type: "live"),
                                ),
                              );
                            },
                            ),
                        ),
                        SizedBox(height: 14.h),
                        SizedBox(
                          height: 292.h,
                          child: ListView.separated(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),

                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: data.live.length,
                            separatorBuilder: (_, __) => SizedBox(width: 12.w),
                            itemBuilder: (context, index) => _SearchLiveCard(
                              reel: data.live[index],
                              // onTap: () => ExploreReelDetailDialog.show(
                              //   context,
                              //   reel: data.live[index],
                              // ),
                              onTap: () => _navigateToSinglePost(
                                context,
                                data.live[index],
                                index,
                                data.live,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 10.h),
                      ],
                      // if (data.rooms.isNotEmpty) ...[
                      //   _SectionHeader(
                      //       title: 'Rooms',
                      //       onViewAllTap: () => context.push(AppRoutes.socialExplore),
                      //     ),
                      //   SizedBox(height: 10.h),
                      //   ...data.rooms
                      //       .map(
                      //         (reel) => Padding(
                      //           padding: EdgeInsets.only(bottom: 10.h),
                      //           child: _SearchRoomCard(
                      //             reel: reel,
                      //             onTap: () => ExploreReelDetailDialog.show(
                      //               context,
                      //               reel: reel,
                      //             ),
                      //           ),
                      //         ),
                      //       )
                      //       .toList(),
                      //   SizedBox(height: 15.h),
                      // ],
                      // if (data.votes.isNotEmpty) ...[
                      //   _SectionHeader(
                      //       title: 'Vote',
                      //       onViewAllTap: () => context.push(AppRoutes.socialExplore),
                      //     ),
                      //   SizedBox(height: 15.h),
                      //   SizedBox(
                      //     height: 246.h,
                      //     child: ListView.separated(
                      //       scrollDirection: Axis.horizontal,
                      //       physics: const BouncingScrollPhysics(),
                      //       itemCount: data.votes.length,
                      //       separatorBuilder: (_, __) => SizedBox(width: 11.w),
                      //       itemBuilder: (context, index) => _SearchVoteCard(
                      //         reel: data.votes[index],
                      //         onTap: () => ExploreReelDetailDialog.show(
                      //           context,
                      //           reel: data.votes[index],
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      //   SizedBox(height: 8.h),
                      // ],
                      SizedBox(height: 40.h),
                    ]),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
  void _navigateToSinglePost(
      BuildContext context,
      dynamic post,
      int index,
      List<dynamic> posts,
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
      context.push(
        '${AppRoutes.socialSinglePost}?postId=${post.realPostId}',
      );
    }
  }
}

class _SearchEmptyState extends StatelessWidget {
  const _SearchEmptyState({
    required this.recentKeywords,
    required this.historyLoaded,
    required this.exploreReels,
    required this.isLoadingExplore,
    required this.onHistoryTap,
    required this.onClearHistory,
  });

  final List<String> recentKeywords;
  final bool historyLoaded;
  final List<Reel> exploreReels;
  final bool isLoadingExplore;
  final void Function(String) onHistoryTap;
  final VoidCallback onClearHistory;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recentKeywords.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent searches',
                style: AppTypography.h3.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF880084),
                ),
              ),
              GestureDetector(
                onTap: onClearHistory,
                child: Text(
                  'Clear',
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 14.sp,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: recentKeywords
                .map(
                  (k) => GestureDetector(
                    onTap: () => onHistoryTap(k),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A2A),
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.history,
                            size: 16.w,
                            color: Colors.white70,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            k,
                            style: AppTypography.bodyMedium.copyWith(
                              fontSize: 14.sp,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          SizedBox(height: 24.h),
        ],
        // if (exploreReels.isNotEmpty || isLoadingExplore) ...[
        //   _SectionHeader(
        //     title: 'Explore',
        //     onViewAllTap: () => context.push(AppRoutes.socialExplore),
        //   ),
        //   SizedBox(height: 11.h),
        //   if (isLoadingExplore)
        //     // SizedBox(
        //     //   height: 189.h,
        //     //   child: Center(
        //     //     child: ThemedLoader(useLightColor: true),
        //     //   ),
        //     // )
        //     SearchShimmer()
        //   else
        //     SizedBox(
        //       height: 189.h,
        //       child: ListView.separated(
        //         scrollDirection: Axis.horizontal,
        //         physics: const BouncingScrollPhysics(),
        //         itemCount: exploreReels.length,
        //         separatorBuilder: (_, __) => SizedBox(width: 8.w),
        //         itemBuilder: (context, index) => _SearchVideoCard(
        //           reel: exploreReels[index],
        //           onTap: () => ExploreReelDetailDialog.show(
        //             context,
        //             reel: exploreReels[index],
        //           ),
        //         ),
        //       ),
        //     ),
        //   SizedBox(height: 24.h),
        // ],
      ],
    );
  }
}

class SearchHeader extends StatelessWidget {
  const SearchHeader({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => context.pop(),
          child: Container(
            width: 40.w,
            height: 40.w,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(1000.r),
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 24.w,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: AppTextField(
            controller: controller,
            hintText: 'Search',
            borderColor: const Color(0xFF2A2A2A),
            focusedBorderColor: AppColors.dashboardPink,
            fillColor: const Color(0xFF2A2A2A),
            textColor: Colors.white,

            height: 52.h,
            borderRadius: BorderRadius.circular(1000.r),
            suffixIcon: Padding(
              padding: EdgeInsets.only(right: 12.w),
              child: Icon(Icons.search, size: 24.w, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onViewAllTap});

  final String title;
  final VoidCallback? onViewAllTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTypography.h3.copyWith(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF880084),
          ),
        ),
        GestureDetector(
          onTap: onViewAllTap,
          child: Text(
            'View All',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}

// Future<Uint8List?> generateThumbnail(String videoUrl) async {
//   try {
//     final uint8list = await VideoThumbnail.thumbnailData(
//       video: videoUrl,
//       imageFormat: ImageFormat.JPEG,
//       maxWidth: 300,
//       quality: 75,
//     );
//     return uint8list;
//   } catch (e) {
//     print("❌ THUMBNAIL ERROR: $e");
//     return null;
//   }
// }
Future<Uint8List?> generateThumbnail(String videoUrl) async {
  try {
    // ✅ cache check
    if (thumbnailCache.containsKey(videoUrl)) {
      return thumbnailCache[videoUrl];
    }

    final uint8list = await VideoThumbnail.thumbnailData(
      video: videoUrl,
      imageFormat: ImageFormat.JPEG,
      maxWidth: 300,
      quality: 75,
    );

    // ✅ save in cache
    if (uint8list != null) {
      thumbnailCache[videoUrl] = uint8list;
    }

    return uint8list;
  } catch (e) {
    print("❌ THUMBNAIL ERROR: $e");
    return null;
  }
}
class _SearchVideoCard extends StatelessWidget {
  const _SearchVideoCard({required this.reel, required this.onTap});

  final Reel reel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // final displayImage = reel.coverImage.isNotEmpty
    //     ? reel.coverImage
    //     : (reel.image.isNotEmpty ? reel.image.first : null);
    final displayImage =
    (reel.coverImage != null && reel.coverImage.isNotEmpty)
        ? reel.coverImage
        : (reel.image != null && reel.image.isNotEmpty
        ? reel.image.first
        : "");
    final views = _formatCount(reel.totalLike ?? 0);
    print("VIDEO URL: $displayImage");

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 111.w,
        height: 189.h,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              // child: displayImage != null
              //     ? Image.network(
              //         displayImage,
              //         width: 111.w,
              //         height: 189.h,
              //         fit: BoxFit.cover,
              //         errorBuilder: (context, error, stackTrace) => Container(
              //           color: const Color(0xFF2A2A2A),
              //           child: Icon(
              //             Icons.play_circle_outline,
              //             size: 40.w,
              //             color: Colors.white,
              //           ),
              //         ),
              //       )
              //     : Container(
              //         color: const Color(0xFF2A2A2A),
              //         child: Icon(
              //           Icons.play_circle_outline,
              //           size: 40.w,
              //           color: Colors.white,
              //         ),
              //       ),
              // child: (displayImage.isNotEmpty)
              //     ? FutureBuilder<Uint8List?>(
              //   future: generateThumbnail(displayImage),
              //   builder: (context, snapshot) {
              //     if (snapshot.connectionState == ConnectionState.waiting) {
              //       return Center(
              //         child: SizedBox(
              //           width: 18,
              //           height: 18,
              //           child: CircularProgressIndicator(strokeWidth: 2),
              //         ),
              //       );
              //     }
              //
              //     if (snapshot.hasData && snapshot.data != null) {
              //       return Image.memory(
              //         snapshot.data!,
              //         width: 111.w,
              //         height: 189.h,
              //         fit: BoxFit.cover,
              //       );
              //     }
              //
              //     return Container(
              //       color: const Color(0xFF2A2A2A),
              //       child: Icon(
              //         Icons.play_circle_outline,
              //         size: 40.w,
              //         color: Colors.white,
              //       ),
              //     );
              //   },
              // )
              //     : Container(
              //   color: const Color(0xFF2A2A2A),
              //   child: Icon(
              //     Icons.play_circle_outline,
              //     size: 40.w,
              //     color: Colors.white,
              //   ),
              // ),
              child: (displayImage.isNotEmpty)
                  ? (thumbnailCache.containsKey(displayImage)
                  ? Image.memory(
                thumbnailCache[displayImage]!,
                width: 111.w,
                height: 189.h,
                fit: BoxFit.cover,
              )
                  : FutureBuilder<Uint8List?>(
                future: generateThumbnail(displayImage),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  }

                  if (snapshot.hasData && snapshot.data != null) {
                    return Image.memory(
                      snapshot.data!,
                      width: 111.w,
                      height: 189.h,
                      fit: BoxFit.cover,
                    );
                  }

                  return Container(
                    color: const Color(0xFF2A2A2A),
                    child: Icon(
                      Icons.play_circle_outline,
                      size: 40.w,
                      color: Colors.white,
                    ),
                  );
                },
              ))
                  : Container(
                color: const Color(0xFF2A2A2A),
                child: Icon(
                  Icons.play_circle_outline,
                  size: 40.w,
                  color: Colors.white,
                ),
              ),

            ),
            Positioned(
              left: 6.w,
              bottom: 10.h,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2623).withOpacity(0.82),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.play_circle_outline,
                      size: 16.w,
                      color: Colors.white,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      views,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}k';
    return count.toString();
  }
}

class _SearchLiveCard extends StatelessWidget {
  const _SearchLiveCard({required this.reel, required this.onTap});

  final ReelModel reel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final displayImage = reel.coverImage.isNotEmpty
        ? reel.coverImage
        : (reel.image.isNotEmpty ? reel.image.first : null);
    final name = reel.senderName ?? 'User';
    final challenge = reel.challenName ?? reel.effectName ?? '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 169.w,
        height: 292.h,
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(6.r),
                  topRight: Radius.circular(6.r),
                ),
                child: displayImage != null
                    ? Image.network(
                        displayImage,
                        width: 169.w,
                        height: 205.h,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFF1D1D1D),
                            child: Icon(
                              Icons.live_tv,
                              size: 40.w,
                              color: Colors.white,
                            ),
                          );
                        },
                      )
                    : Container(
                        color: const Color(0xFF1D1D1D),
                        child: Icon(
                          Icons.live_tv,
                          size: 40.w,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            Container(
              padding: EdgeInsets.only(
                left: 9.w,
                top: 12.h,
                right: 9.w,
                bottom: 12.h,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF1D1D1D),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(6.r),
                  bottomRight: Radius.circular(6.r),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$name is now live',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  if (challenge.isNotEmpty)
                    Text(
                      challenge,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  SizedBox(height: 8.h),
                  Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 35.w,
                        vertical: 5.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDADADA).withOpacity(0.36),
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      child: Text(
                        'Join',
                        style: AppTypography.bodySmall.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchRoomCard extends StatelessWidget {
  const _SearchRoomCard({required this.reel, required this.onTap});

  final ReelModel reel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final displayImage = reel.coverImage.isNotEmpty
        ? reel.coverImage
        : (reel.image.isNotEmpty ? reel.image.first : null);
    final title = reel.title.isNotEmpty
        ? reel.title
        : (reel.caption ?? reel.description);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 123.h,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A).withOpacity(0.51),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            Container(
              width: 105.w,
              height: 105.h,
              margin: EdgeInsets.all(9.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: displayImage != null
                    ? Image.network(
                        displayImage,
                        width: 105.w,
                        height: 105.h,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.white,
                            child: Icon(
                              Icons.music_note,
                              size: 40.w,
                              color: Colors.black,
                            ),
                          );
                        },
                      )
                    : Container(
                        color: Colors.white,
                        child: Icon(
                          Icons.music_note,
                          size: 40.w,
                          color: Colors.black,
                        ),
                      ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: 9.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.isNotEmpty ? title : 'Room',
                      style: AppTypography.bodyLarge.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 15.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDADADA).withOpacity(0.36),
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Text(
                            'Follow',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        SizedBox(width: 9.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 15.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDADADA).withOpacity(0.36),
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                          child: Text(
                            'Remix',
                            style: AppTypography.bodySmall.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchVoteCard extends StatelessWidget {
  const _SearchVoteCard({required this.reel, required this.onTap});

  final ReelModel reel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final displayImage = reel.coverImage.isNotEmpty
        ? reel.coverImage
        : (reel.image.isNotEmpty ? reel.image.first : null);
    final title = reel.title.isNotEmpty
        ? reel.title
        : '${reel.voteCount ?? 0} vote${(reel.voteCount ?? 0) == 1 ? '' : 's'}';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 169.w,
        height: 246.h,
        decoration: BoxDecoration(
          color: const Color(0xFF1D1D1D),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 22.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 9.w),
              child: Text(
                title,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: 19.h),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 0.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6.r),
                  child: displayImage != null
                      ? Image.network(
                          displayImage,
                          width: 169.w,
                          height: 153.h,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFF1D1D1D),
                              child: Icon(
                                Icons.how_to_vote,
                                size: 40.w,
                                color: Colors.white,
                              ),
                            );
                          },
                        )
                      : Container(
                          color: const Color(0xFF1D1D1D),
                          child: Icon(
                            Icons.how_to_vote,
                            size: 40.w,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFDADADA).withOpacity(0.36),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  'Vote',
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}

// class SearchShimmer extends StatelessWidget {
//   const SearchShimmer({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         // Section title shimmer
//         Padding(
//           padding: EdgeInsets.symmetric(horizontal: 12.w),
//           child: _shimmerBox(height: 20.h, width: 120.w),
//         ),
//         SizedBox(height: 12.h),
//
//         // Horizontal list shimmer (videos)
//         SizedBox(
//           height: 189.h,
//           child: ListView.separated(
//             scrollDirection: Axis.horizontal,
//             padding: EdgeInsets.symmetric(horizontal: 12.w),
//             itemCount: 5,
//             separatorBuilder: (_, __) => SizedBox(width: 8.w),
//             itemBuilder: (_, __) => _shimmerBox(
//               height: 189.h,
//               width: 111.w,
//               radius: 14.r,
//             ),
//           ),
//         ),
//
//         SizedBox(height: 20.h),
//
//         // Live section shimmer
//         Padding(
//           padding: EdgeInsets.symmetric(horizontal: 12.w),
//           child: _shimmerBox(height: 20.h, width: 100.w),
//         ),
//         SizedBox(height: 12.h),
//
//         SizedBox(
//           height: 292.h,
//           child: ListView.separated(
//             scrollDirection: Axis.horizontal,
//             padding: EdgeInsets.symmetric(horizontal: 12.w),
//             itemCount: 3,
//             separatorBuilder: (_, __) => SizedBox(width: 12.w),
//             itemBuilder: (_, __) => _shimmerBox(
//               height: 292.h,
//               width: 169.w,
//               radius: 14.r,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _shimmerBox({
//     required double height,
//     required double width,
//     double radius = 8,
//   }) {
//     return Shimmer.fromColors(
//       baseColor: const Color(0xFF2A2A2A),
//       highlightColor: const Color(0xFF3A3A3A),
//       child: Container(
//         height: height,
//         width: width,
//         decoration: BoxDecoration(
//           color: Colors.grey,
//           borderRadius: BorderRadius.circular(radius),
//         ),
//       ),
//     );
//   }
// }

// class SearchShimmer extends StatelessWidget {
//   const SearchShimmer({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//
//         /// 🔥 VIDEOS TITLE
//         Padding(
//           padding: EdgeInsets.symmetric(horizontal: 12.w),
//           child: _shimmerBox(height: 18.h, width: 100.w),
//         ),
//         SizedBox(height: 10.h),
//
//         /// 🔥 VIDEOS LIST (MATCH EXACT CARD SIZE)
//         SizedBox(
//           height: 189.h,
//           child: ListView.separated(
//             scrollDirection: Axis.horizontal,
//             padding: EdgeInsets.symmetric(horizontal: 12.w),
//             itemCount: 3,
//             separatorBuilder: (_, __) => SizedBox(width: 10.w),
//             itemBuilder: (_, __) => _shimmerBox(
//               height: 189.h,
//               width: 111.w,
//               radius: 14.r,
//             ),
//           ),
//         ),
//
//         SizedBox(height: 20.h),
//
//         /// 🔥 LIVE TITLE
//         Padding(
//           padding: EdgeInsets.symmetric(horizontal: 12.w),
//           child: _shimmerBox(height: 18.h, width: 80.w),
//         ),
//         SizedBox(height: 12.h),
//
//         /// 🔥 LIVE CARDS (MATCH EXACT HEIGHT)
//         SizedBox(
//           height: 292.h,
//           child: ListView.separated(
//             scrollDirection: Axis.horizontal,
//             padding: EdgeInsets.symmetric(horizontal: 12.w),
//             itemCount: 2,
//             separatorBuilder: (_, __) => SizedBox(width: 12.w),
//             itemBuilder: (_, __) => Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//
//                 /// IMAGE
//                 _shimmerBox(
//                   height: 205.h,
//                   width: 169.w,
//                   radius: 14.r,
//                 ),
//
//                 SizedBox(height: 8.h),
//
//                 /// TEXT LINE 1
//                 _shimmerBox(height: 12.h, width: 120.w),
//
//                 SizedBox(height: 6.h),
//
//                 /// BUTTON
//                 Center(
//                   child: _shimmerBox(
//                     height: 28.h,
//                     width: 90.w,
//                     radius: 50.r,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//
//         SizedBox(height: 20.h),
//       ],
//     );
//   }
//
//   Widget _shimmerBox({
//     required double height,
//     required double width,
//     double radius = 8,
//   }) {
//     return Shimmer.fromColors(
//       baseColor: const Color(0xFF2A2A2A),
//       highlightColor: const Color(0xFF3A3A3A),
//       child: Container(
//         height: height,
//         width: width,
//         decoration: BoxDecoration(
//           color: Colors.grey,
//           borderRadius: BorderRadius.circular(radius),
//         ),
//       ),
//     );
//   }
// }

class SearchShimmer extends StatelessWidget {
  const SearchShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        /// 🔥 VIDEOS HEADER (Title + View All)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 0.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _shimmerBox(height: 18.h, width: 80.w),
              _shimmerBox(height: 14.h, width: 60.w),
            ],
          ),
        ),
        SizedBox(height: 12.h),

        /// 🔥 VIDEOS LIST
        SizedBox(
          height: 189.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 0.w),
            itemCount: 3,
            separatorBuilder: (_, __) => SizedBox(width: 8.w),
            itemBuilder: (_, __) => _shimmerBox(
              height: 189.h,
              width: 111.w,
              radius: 14.r,
            ),
          ),
        ),

        SizedBox(height: 20.h),

        /// 🔥 LIVE HEADER (Title + View All)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _shimmerBox(height: 18.h, width: 60.w),
              _shimmerBox(height: 14.h, width: 60.w),
            ],
          ),
        ),
        SizedBox(height: 12.h),

        /// 🔥 LIVE CARDS (EXACT MATCH)
        SizedBox(
          height: 292.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 0.w),
            itemCount: 2,
            separatorBuilder: (_, __) => SizedBox(width: 12.w),
            itemBuilder: (_, __) => Container(
              width: 169.w,
              decoration: BoxDecoration(
                color: const Color(0xFF1D1D1D),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// 🔥 TOP IMAGE
                  ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(14.r),
                      topRight: Radius.circular(14.r),
                    ),
                    child: _shimmerBox(
                      height: 205.h,
                      width: 169.w,
                      radius: 0,
                    ),
                  ),

                  /// 🔥 BOTTOM CONTENT
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 10.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        /// TEXT LINE
                        _shimmerBox(height: 12.h, width: 120.w),

                        SizedBox(height: 10.h),

                        /// BUTTON
                        Center(
                          child: _shimmerBox(
                            height: 30.h,
                            width: 100.w,
                            radius: 50.r,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        SizedBox(height: 20.h),
      ],
    );
  }

  Widget _shimmerBox({
    required double height,
    required double width,
    double radius = 8,
  }) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF2A2A2A),
      highlightColor: const Color(0xFF3A3A3A),
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}