
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/search_keywords_storage.dart';
import 'package:mr_amani_customer_app/core/widgets/inputs/app_text_field.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/reel_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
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

  void _onSearchChanged() {
    _debounceTimer?.cancel();

    final query = _searchController.text.trim();

    _debounceTimer = Timer(_debounceDuration, () {
      if (!mounted) return;

      // ✅ Empty ho ya keyword ho — dono case me API call hogi
      // context.read<SocialReelProvider>().loadSearchHomeData(query);

      context.read<SocialReelProvider>().loadSearchHomeData(
        query,
        filter: "all", // ✅ default
      );
      // ✅ Sirf tab save karo jab empty na ho
      if (query.isNotEmpty) {
        SearchKeywordsStorage.addKeyword(query);
        _loadRecentKeywords();
      }
    });
  }


  void _onHistoryTap(String keyword) {
    _searchController.text = keyword;
    _searchController.selection = TextSelection.collapsed(
      offset: keyword.length,
    );

    // context.read<SocialReelProvider>().loadSearchHomeData(keyword);
    context.read<SocialReelProvider>().loadSearchHomeData(
      keyword,
      filter: "all", // ✅ safe
    );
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
                padding: EdgeInsets.fromLTRB(0.w, 0.h, 0.w, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      SearchHeader(controller: _searchController),
                      SizedBox(height: 16.h),
                      SearchCategoryBar(
                        onTabChange: (type) {
                          final query = _searchController.text.trim();

                          // context.read<SocialReelProvider>().loadSearchHomeData(
                          //   query,
                          //   type: type, // 🔥 KEY PASS
                          // );
                          context.read<SocialReelProvider>().loadSearchHomeData(
                            query,
                            filter: type, // ✅ MAIN FIX
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(0.w, 20.h, 0.w, 0),
                sliver: SliverToBoxAdapter(
                  child: Consumer<SocialReelProvider>(
                    builder: (context, provider, _) {

                      if (provider.isLoadingSearch) {
                        final filter = provider.selectedFilter ?? "all";

                        switch (filter) {
                          case "users":
                            return const UserShimmer();

                          case "videos":
                            return const VideoShimmer();

                          case "live":
                            return const LiveShimmer();

                          case "sounds":
                            return const SoundShimmer();

                          case "hashtags":
                            return const HashtagShimmer();

                          default:
                            return const SearchShimmer(); // all
                        }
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
                          onRemoveHistory: (keyword) async {
                            await SearchKeywordsStorage.removeKeyword(keyword);
                            _loadRecentKeywords();
                          },
                        );
                      }
                      final hasAnyResults =
                          data != null &&
                          (data.videos.isNotEmpty ||
                              data.live.isNotEmpty ||
                              data.rooms.isNotEmpty ||
                              data.votes.isNotEmpty ||
                              data.sounds.isNotEmpty ||
                              data.hashtags.isNotEmpty ||
                              (data.friends.isNotEmpty));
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


                  if (data == null || provider.isLoadingSearch) {
                    return const SliverToBoxAdapter(child: SizedBox.shrink());
                  }
                  return SliverList(
                    delegate: SliverChildListDelegate([
                      if (query.isNotEmpty && data.friends.isNotEmpty) ...[
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          itemCount: data.friends.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            final user = data.friends[index];

                            final image = (user.userImage.isNotEmpty)
                                ? user.userImage
                                : "";

                            final creatorName =
                                "${user.firstName ?? ""} ${user.lastName ?? ""}"
                                    .trim();

                            final creatorSubtitle = user.bio ?? "";

                            return InkWell(
                              onTap: () {
                                context.push(
                                  AppRoutes.socialUserProfile,
                                  extra: {
                                    'userId': (user.userId ?? "").toString(),
                                    'creatorId': user.userId,
                                    'userName': creatorName,
                                    'userAvatar': image,
                                    'userBio': creatorSubtitle,
                                    'isFollowed': false,
                                    'isOwnProfile': false,
                                  },
                                );
                              },
                              borderRadius: BorderRadius.circular(12.r),
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 6.h),
                                child: Row(
                                  children: [
                                    /// 🔥 AVATAR
                                    Container(
                                      width: 52.w,
                                      height: 52.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2A2A2A),
                                        shape: BoxShape.circle,
                                      ),
                                      child: ClipOval(
                                        child: image.isNotEmpty
                                            ? Image.network(
                                                image,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) {
                                                  return _defaultAvatar();
                                                },
                                              )
                                            : _defaultAvatar(),
                                      ),
                                    ),

                                    SizedBox(width: 12.w),

                                    /// 🔥 TEXT
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            creatorName.isEmpty
                                                ? "Unknown User"
                                                : creatorName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.bodyMedium
                                                .copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14.sp,
                                                ),
                                          ),
                                          SizedBox(height: 4.h),
                                          if (creatorSubtitle.isNotEmpty)
                                            Text(
                                              creatorSubtitle,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.bodySmall
                                                  .copyWith(
                                                    color: Colors.white70,
                                                    fontSize: 12.sp,
                                                  ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        SizedBox(height: 20.h),
                      ],

                      if (data.users.isNotEmpty) ...[
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          itemCount: data.users.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            final user = data.users[index];

                            final image = user.userImage.isNotEmpty
                                ? user.userImage
                                : "";

                            final creatorName =
                                "${user.firstName ?? ""} ${user.lastName ?? ""}"
                                    .trim();

                            final creatorSubtitle = user.bio ?? "";

                            return InkWell(
                              onTap: () {
                                context.push(
                                  AppRoutes.socialUserProfile,
                                  extra: {
                                    'userId': user.userId.toString(),
                                    'creatorId': user.userId,
                                    'userName': creatorName,
                                    'userAvatar': image,
                                    'userBio': creatorSubtitle,
                                    'isFollowed': false,
                                    'isOwnProfile': false,
                                  },
                                );
                              },
                              borderRadius: BorderRadius.circular(12.r),
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 6.h),
                                child: Row(
                                  children: [
                                    /// 🔥 AVATAR (same as friends)
                                    Container(
                                      width: 52.w,
                                      height: 52.w,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF2A2A2A),
                                        shape: BoxShape.circle,
                                      ),
                                      child: ClipOval(
                                        child: image.isNotEmpty
                                            ? Image.network(
                                                image,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) {
                                                  return _defaultAvatar();
                                                },
                                              )
                                            : _defaultAvatar(),
                                      ),
                                    ),

                                    SizedBox(width: 12.w),

                                    /// 🔥 TEXT (same as friends)
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            creatorName.isEmpty
                                                ? "Unknown User"
                                                : creatorName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.bodyMedium
                                                .copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14.sp,
                                                ),
                                          ),
                                          SizedBox(height: 4.h),
                                          if (creatorSubtitle.isNotEmpty)
                                            Text(
                                              creatorSubtitle,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppTypography.bodySmall
                                                  .copyWith(
                                                    color: Colors.white70,
                                                    fontSize: 12.sp,
                                                  ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        SizedBox(height: 20.h),
                      ],
                      if (data.videos.isNotEmpty) ...[

                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: data.videos.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3, // 🔥 3 column like figma
                                  crossAxisSpacing: 8.w,
                                  mainAxisSpacing: 10.h,
                                  childAspectRatio: 111 / 189,
                                ),
                            itemBuilder: (context, index) {
                              return _SearchVideoCard(
                                reel: data.videos[index],
                                onTap: () => _navigateToSinglePost(
                                  context,
                                  data.videos[index],
                                  index,
                                  data.videos,
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 18.h),
                      ],
                      if (data.sounds.isNotEmpty) ...[
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: Text(
                            "Sounds",
                            style: AppTypography.bodyMedium.copyWith(
                              color: Colors.white,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        SizedBox(height: 10.h),

                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          itemCount: data.sounds.length,
                          separatorBuilder: (_, __) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            final sound = data.sounds[index];

                            /// 🔥 NAME HANDLE (URL vs TEXT)
                            final isUrl = sound.name.startsWith("http");
                            final title = isUrl ? "Audio Track" : sound.name;

                            final count = sound.count ?? 0;

                            /// 🔥 IMAGE HANDLE
                            final image = (sound.image ?? "").toString();

                            return InkWell(
                              onTap: () {
                                // 👉 future: open sound videos
                              },
                              borderRadius: BorderRadius.circular(12.r),
                              child: Container(
                                padding: EdgeInsets.all(10.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A1A1A),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Row(
                                  children: [
                                    /// 🔥 IMAGE / ICON
                                    Container(
                                      width: 50.w,
                                      height: 50.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2A2A2A),
                                        borderRadius: BorderRadius.circular(
                                          10.r,
                                        ),
                                      ),
                                      child:
                                          image.isNotEmpty &&
                                              image.startsWith("http")
                                          ? ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                              child: Image.network(
                                                image,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) {
                                                  return _musicIcon();
                                                },
                                              ),
                                            )
                                          : _musicIcon(),
                                    ),

                                    SizedBox(width: 12.w),

                                    /// 🔥 TEXT
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.bodyMedium
                                                .copyWith(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14.sp,
                                                ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            "$count videos",
                                            style: AppTypography.bodySmall
                                                .copyWith(
                                                  color: Colors.white70,
                                                  fontSize: 12.sp,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    /// 🔥 PLAY ICON
                                    Icon(
                                      Icons.play_arrow,
                                      color: Colors.white,
                                      size: 20.sp,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        SizedBox(height: 20.h),
                      ],

                      // if (data.live.isNotEmpty) ...[
                      //   // Padding(
                      //   //   padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      //   //   child: _SectionHeader(
                      //   //       title: 'Live',
                      //   //       // onViewAllTap: () => context.push(AppRoutes.socialExplore),
                      //   //     onViewAllTap: () {
                      //   //       Navigator.push(
                      //   //         context,
                      //   //         MaterialPageRoute(
                      //   //           builder: (_) => const SearchViewAllPage(type: "live"),
                      //   //         ),
                      //   //       );
                      //   //     },
                      //   //     ),
                      //   // ),
                      //   // SizedBox(height: 14.h),
                      //   SizedBox(
                      //     height: 292.h,
                      //     child: ListView.separated(
                      //       padding: EdgeInsets.symmetric(horizontal: 12.w),
                      //
                      //       scrollDirection: Axis.horizontal,
                      //       physics: const BouncingScrollPhysics(),
                      //       itemCount: data.live.length,
                      //       separatorBuilder: (_, __) => SizedBox(width: 12.w),
                      //       itemBuilder: (context, index) => _SearchLiveCard(
                      //         reel: data.live[index],
                      //         // onTap: () => ExploreReelDetailDialog.show(
                      //         //   context,
                      //         //   reel: data.live[index],
                      //         // ),
                      //         onTap: () => _navigateToSinglePost(
                      //           context,
                      //           data.live[index],
                      //           index,
                      //           data.live,
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      //   SizedBox(height: 10.h),
                      // ],
                      if (data.live.isNotEmpty) ...[
                        GridView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          shrinkWrap: true,
                          physics:
                              const NeverScrollableScrollPhysics(), // no scroll inside
                          itemCount: data.live.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3, // 3 items per row
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 12.h,
                                childAspectRatio:
                                    0.65, // adjust according to your card UI
                              ),
                          itemBuilder: (context, index) {
                            return _SearchLiveCard(
                              reel: data.live[index],
                              onTap: () => _navigateToSinglePost(
                                context,
                                data.live[index],
                                index,
                                data.live,
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 10.h),
                      ],

                      if (data.hashtags.isNotEmpty) ...[
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: Text(
                            "Trending Hashtags",
                            style: TextStyle(
                              fontSize: 16.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(height: 12.h),

                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: Wrap(
                            spacing: 10.w,
                            runSpacing: 10.h,
                            children: List.generate(data.hashtags.length, (
                              index,
                            ) {
                              final item = data.hashtags[index];

                              return GestureDetector(
                                onTap: () {
                                  // navigate or filter apply
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                    vertical: 10.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        "#${item.hashtag}",
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(width: 6.w),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 6.w,
                                          vertical: 2.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black,
                                          borderRadius: BorderRadius.circular(
                                            6.r,
                                          ),
                                        ),
                                        child: Text(
                                          "${item.count}",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10.sp,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),

                        SizedBox(height: 16.h),
                      ],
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

  Widget _musicIcon() {
    return Center(
      child: Icon(Icons.music_note, color: Colors.white, size: 24.sp),
    );
  }

  Widget _defaultAvatar() {
    return Container(
      color: const Color(0xFF2A2A2A),
      child: Center(
        child: Icon(Icons.person, color: Colors.white, size: 22.w),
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
        extra: {'posts': posts, 'initialIndex': index},
      );
    } else {
      context.push('${AppRoutes.socialSinglePost}?postId=${post.realPostId}');
    }
  }
}

class SearchCategoryBar extends StatefulWidget {
  final Function(String type) onTabChange;

  const SearchCategoryBar({super.key, required this.onTabChange});

  @override
  State<SearchCategoryBar> createState() => _SearchCategoryBarState();
}

class _SearchCategoryBarState extends State<SearchCategoryBar> {
  int selectedIndex = 0;


  final List<Map<String, dynamic>> categories = [
    {"key": "all", "label": "All", "icon": Icons.apps},
    {"key": "users", "label": "Users", "icon": Icons.person_sharp,"image":"assets/images/social/double_user.svg"},
    {"key": "sounds", "label": "Sounds", "icon": Icons.music_note,"image":"assets/images/social/music.svg"},
    {"key": "videos", "label": "Videos", "icon": Icons.videocam,"image":"assets/images/social/video.svg"},
    {"key": "beauty", "label": "Beauty", "icon": Icons.brush},
    {"key": "live", "label": "Live", "icon": Icons.live_tv_rounded},
    {"key": "hashtags", "label": "Hashtags", "icon": Icons.tag},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: categories.length,
        separatorBuilder: (_, __) => SizedBox(width: 10.w),
        itemBuilder: (context, index) {
          final item = categories[index];
          final isSelected = selectedIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() => selectedIndex = index);
              widget.onTabChange(item["key"]); // 🔥 API KEY PASS
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              height: 30.h,
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [
                          Color(0xFFF9246B), // 🔥 start
                          Color(0xFFF9246B), // 🔥 end
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      )
                    : null,
                color: isSelected ? null : const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item["image"] != null)
                    SvgPicture.asset(
                      item["image"],
                      width: 18.w,
                      height: 18.w,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    )
                  else
                    Icon(
                      item["icon"],
                      size: 20.w,
                      color: Colors.white,
                    ),

                  SizedBox(width: 6.w),
                  Text(
                    item["label"],
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class SearchHeader extends StatefulWidget {
  const SearchHeader({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<SearchHeader> createState() => _SearchHeaderState();
}

class _SearchHeaderState extends State<SearchHeader> {
  @override
  void initState() {
    super.initState();

    widget.controller.addListener(() {
      setState(() {}); // 🔥 update UI for clear icon
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(() {});
    super.dispose();
  }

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
              Icons.arrow_back,
              size: 24.w,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(width: 10.w),

        /// 🔥 SEARCH FIELD
        Expanded(
          child: AppTextField(
            controller: widget.controller,
            hintText: 'Search',
            borderColor: const Color(0xFF2A2A2A),
            focusedBorderColor: AppColors.dashboardPink,
            fillColor: const Color(0xFF2A2A2A),
            textColor: Colors.white,
            height: 52.h,
            borderRadius: BorderRadius.circular(16.r),

            /// ✅ LEFT ICON
            prefix: Padding(
              padding: EdgeInsets.only(left: 12.w, right: 6.w),
              child: Icon(Icons.search, size: 22.w, color: Colors.white),
            ),

            /// ✅ RIGHT CLEAR ICON
            suffixIcon: widget.controller.text.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      widget.controller.clear();
                    },
                    child: Padding(
                      padding: EdgeInsets.only(right: 12.w),
                      child: Icon(Icons.close, size: 22.w, color: Colors.white),
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

Future<Uint8List?> generateThumbnail(String videoUrl) async {
  try {
    if (thumbnailCache.containsKey(videoUrl)) {
      return thumbnailCache[videoUrl];
    }

    final uint8list = await VideoThumbnail.thumbnailData(
      video: videoUrl,
      imageFormat: ImageFormat.JPEG,
      maxWidth: 300,
      quality: 75,
    );

    if (uint8list != null) {
      thumbnailCache[videoUrl] = uint8list;
    }

    return uint8list;
  } catch (e) {
    return null;
  }
}

class _SearchVideoCard extends StatelessWidget {
  const _SearchVideoCard({required this.reel, required this.onTap});

  final ReelModel reel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    /// 🔥 GET VIDEO URL
    final videoUrl = (reel.videoUrl.isNotEmpty) ? reel.videoUrl.first : "";

    final views = _formatCount(reel.viewCount ?? 0);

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
            /// 🔥 THUMBNAIL FROM VIDEO
            ClipRRect(
              borderRadius: BorderRadius.circular(6.r),
              child: videoUrl.isNotEmpty
                  ? FutureBuilder<Uint8List?>(
                      future: generateThumbnail(videoUrl),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Container(color: const Color(0xFF2A2A2A));
                        }

                        if (snapshot.hasData && snapshot.data != null) {
                          return Image.memory(
                            snapshot.data!,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                          );
                        }

                        return Container(color: const Color(0xFF2A2A2A));
                      },
                    )
                  : Container(color: const Color(0xFF2A2A2A)),
            ),

            /// 🔥 CENTER PLAY ICON
            Center(
              child: Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.35),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 26.w,
                ),
              ),
            ),

            /// 🔥 VIEW COUNT
            Positioned(
              left: 6.w,
              bottom: 10.h,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset("assets/icons/social/eye.svg"),

                    SizedBox(width: 4.w),
                    Text(
                      views,
                      style: TextStyle(fontSize: 12.sp, color: Colors.white),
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

class UserShimmer extends StatelessWidget {
  const UserShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: 5,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (_, __) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        child: Row(
          children: [
            _circle(52),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_box(14, 120), SizedBox(height: 6), _box(12, 180)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VideoShimmer extends StatelessWidget {
  const VideoShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      itemCount: 6,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8.w,
        mainAxisSpacing: 10.h,
        childAspectRatio: 111 / 189,
      ),
      itemBuilder: (_, __) => _box(189, 111, radius: 14),
    );
  }
}

class LiveShimmer extends StatelessWidget {
  const LiveShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 292.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        separatorBuilder: (_, __) => SizedBox(width: 12.w),
        itemBuilder: (_, __) => Container(
          width: 169.w,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14.r)),
          child: Column(
            children: [
              _box(205, 169),
              SizedBox(height: 8),
              _box(12, 120),
              SizedBox(height: 10),
              _box(30, 100, radius: 50),
            ],
          ),
        ),
      ),
    );
  }
}

class SoundShimmer extends StatelessWidget {
  const SoundShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: 6,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (_, __) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        child: Row(
          children: [
            _circle(50),
            SizedBox(width: 12),
            Expanded(child: _box(14, 180)),
          ],
        ),
      ),
    );
  }
}

class HashtagShimmer extends StatelessWidget {
  const HashtagShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: List.generate(10, (_) => _box(36, 100, radius: 20)),
    );
  }
}

Widget _box(double h, double w, {double radius = 8}) {
  return Shimmer.fromColors(
    baseColor: const Color(0xFF2A2A2A),
    highlightColor: const Color(0xFF3A3A3A),
    child: Container(
      height: h,
      width: w,
      decoration: BoxDecoration(
        color: Colors.grey,
        borderRadius: BorderRadius.circular(radius),
      ),
    ),
  );
}

Widget _circle(double size) {
  return Shimmer.fromColors(
    baseColor: const Color(0xFF2A2A2A),
    highlightColor: const Color(0xFF3A3A3A),
    child: Container(
      height: size,
      width: size,
      decoration: const BoxDecoration(
        color: Colors.grey,
        shape: BoxShape.circle,
      ),
    ),
  );
}

class SearchShimmer extends StatelessWidget {
  const SearchShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// 🔥 CATEGORY BAR SHIMMER
        // SizedBox(
        //   height: 42.h,
        //   child: ListView.separated(
        //     scrollDirection: Axis.horizontal,
        //     padding: EdgeInsets.symmetric(horizontal: 16.w),
        //     itemCount: 6,
        //     separatorBuilder: (_, __) => SizedBox(width: 8.w),
        //     itemBuilder: (_, __) => _box(30.h, 80.w, 50.r),
        //   ),
        // ),

        // SizedBox(height: 16.h),

        /// 🔥 GRID SHIMMER (MAIN FIX)
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 6.w),
          itemCount: 10,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8.w,
            mainAxisSpacing: 10.h,
            childAspectRatio: 111 / 189,
          ),
          itemBuilder: (_, __) => _box(189.h, 111.w, 14.r),
        ),

        SizedBox(height: 20.h),
      ],
    );
  }

  Widget _box(double h, double w, double r) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF2A2A2A),
      highlightColor: const Color(0xFF3A3A3A),
      child: Container(
        height: h,
        width: w,
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: BorderRadius.circular(r),
        ),
      ),
    );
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
                      fontSize: 11.sp,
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
                        horizontal: 25.w,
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


class _SearchEmptyState extends StatelessWidget {
  const _SearchEmptyState({
    required this.recentKeywords,
    required this.historyLoaded,
    required this.exploreReels,
    required this.isLoadingExplore,
    required this.onHistoryTap,
    required this.onClearHistory,
    required this.onRemoveHistory, // NEW
  });

  final List<String> recentKeywords;
  final bool historyLoaded;
  final List<Reel> exploreReels;
  final bool isLoadingExplore;
  final void Function(String) onHistoryTap;
  final VoidCallback onClearHistory;
  final void Function(String keyword) onRemoveHistory;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        /// ---------------- Recent Searches ----------------

        if (recentKeywords.isNotEmpty) ...[

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Row(
              children: [

                Expanded(
                  child: Text(
                    "Recent searches",
                    style: AppTypography.h3.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                ),

                InkWell(
                  onTap: onClearHistory,
                  borderRadius: BorderRadius.circular(100.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xff151515),
                      borderRadius: BorderRadius.circular(100.r),
                      border: Border.all(
                        color: Colors.white10,
                      ),
                    ),
                    child: Text(
                      "Clear all",
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 18.h),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recentKeywords.length,
            separatorBuilder: (_, __) => SizedBox(height: 18.h),
            itemBuilder: (context, index) {

              final keyword = recentKeywords[index];

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: InkWell(
                  onTap: () => onHistoryTap(keyword),
                  child: Row(
                    children: [

                      Icon(
                        Icons.history,
                        color: Colors.white70,
                        size: 22.sp,
                      ),

                      SizedBox(width: 14.w),

                      Expanded(
                        child: Text(
                          keyword,
                          style: AppTypography.bodyMedium.copyWith(
                            color: Colors.white,
                            fontSize: 16.sp,
                          ),
                        ),
                      ),

                      GestureDetector(
                        onTap: () => onRemoveHistory(keyword),
                        child: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 22.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          SizedBox(height: 30.h),
        ],

        /// ---------------- You May Like ----------------

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Text(
            "You may like",
            style: AppTypography.h3.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18.sp,
            ),
          ),
        ),

        SizedBox(height: 16.h),

      ],
    );
  }
}