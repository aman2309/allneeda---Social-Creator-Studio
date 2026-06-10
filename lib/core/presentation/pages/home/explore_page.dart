import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/utils/audio_post_utils.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';

/// Explore page with Instagram-style masonry grid layout (no text on posts)
// class ExplorePage extends StatefulWidget {
//   const ExplorePage({super.key, required this.localizations});
//
//   final AppLocalizations localizations;
//
//   @override
//   State<ExplorePage> createState() => _ExplorePageState();
// }
//
// class _ExplorePageState extends State<ExplorePage> {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<SocialReelProvider>().loadExploreReels();
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.black,
//       padding: EdgeInsets.only(top: 60.h),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           Expanded(
//             child: Consumer<SocialReelProvider>(
//               builder: (context, provider, child) {
//                 if (provider.isLoadingExplore) {
//                   return const Center(
//                     child: ThemedLoader(useLightColor: true),
//                   );
//                 }
//
//                 if (provider.error != null) {
//                   return Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           'Error loading explore reels',
//                           style: TextStyle(color: Colors.white),
//                         ),
//                         SizedBox(height: 16.h),
//                         ElevatedButton(
//                           onPressed: () => provider.loadExploreReels(),
//                           child: Text('Retry'),
//                         ),
//                       ],
//                     ),
//                   );
//                 }
//
//                 final reels = provider.exploreReels;
//                 if (reels.isEmpty) {
//                   return Center(
//                     child: Text(
//                       'No reels found',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   );
//                 }
//
//                 return RefreshIndicator(
//                   onRefresh: () async {
//                     await provider.loadExploreReels();
//                   },
//                   color: Colors.white,
//                   backgroundColor: Colors.black.withOpacity(0.5),
//                   child: _ExploreMasonryGrid(reels: reels),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

final Map<String, Future<Uint8List?>> _exploreVideoThumbnailFutures = {};

Future<Uint8List?> _loadExploreVideoThumbnail(String videoUrl) {
  final normalizedUrl = _normalizeMediaUrl(videoUrl);
  if (normalizedUrl.isEmpty) return Future<Uint8List?>.value();

  return _exploreVideoThumbnailFutures.putIfAbsent(
    normalizedUrl,
    () =>
        VideoThumbnail.thumbnailData(
          video: normalizedUrl,
          imageFormat: ImageFormat.JPEG,
          maxWidth: 400,
          quality: 78,
        ).catchError((Object error) {
          debugPrint('Explore video thumbnail error: $error');
          return null;
        }),
  );
}

List<String> _mediaUrls(dynamic raw) {
  if (raw == null) return const [];
  if (raw is List) {
    return raw
        .map(_mediaUrlString)
        .where((e) => e != null)
        .cast<String>()
        .map(_normalizeMediaUrl)
        .where((e) => e.isNotEmpty)
        .toList();
  }

  final value = _mediaUrlString(raw)?.trim() ?? '';
  if (value.isEmpty || value == '[]') return const [];
  return [_normalizeMediaUrl(value)];
}

String? _mediaUrlString(dynamic raw) {
  if (raw == null) return null;
  if (raw is Map<String, dynamic>) {
    const urlKeys = [
      'url',
      'path',
      'mediaUrl',
      'media_url',
      'secure_url',
      'Location',
      'location',
    ];
    for (final key in urlKeys) {
      final value = _mediaUrlString(raw[key]);
      if (value != null && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }
  final value = raw.toString().trim();
  return value.isEmpty ? null : value;
}

String _normalizeMediaUrl(String? url) {
  final trimmed = url?.trim() ?? '';
  if (trimmed.isEmpty) return '';
  if (trimmed.startsWith('//')) return 'https:$trimmed';
  if (trimmed.startsWith('http://') ||
      trimmed.startsWith('https://') ||
      trimmed.startsWith('file://') ||
      trimmed.startsWith('/')) {
    return trimmed;
  }
  if (trimmed.startsWith('www.')) return 'https://$trimmed';

  // Match dashboard media handling for backend paths missing their scheme.
  return 'https://amani-dev.$trimmed';
}

bool _isVideoMediaUrl(String url) {
  final lower = url.toLowerCase();
  return lower.contains('.mp4') ||
      lower.contains('.mov') ||
      lower.contains('.m4v') ||
      lower.contains('.webm') ||
      lower.contains('.m3u8') ||
      lower.contains('/video');
}

bool _hasVideoMedia(dynamic reel) => _mediaUrls(reel.videoUrl).isNotEmpty;

String? _firstUsableImageUrl(List<String> urls) {
  for (final url in urls) {
    if (!_isVideoMediaUrl(url)) return url;
  }
  return null;
}

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, required this.localizations});
  final AppLocalizations localizations;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final ScrollController _scrollController = ScrollController();

  int _page = 1;
  bool _isLoadingMore = false;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   context.read<SocialReelProvider>().loadExploreReels(page: 1);
    // });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SocialReelProvider>().loadExploreReels(
        page: 1,
        limit: 20, // ✅ ADD
      );
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final provider = context.read<SocialReelProvider>();

    // if (_scrollController.position.pixels >=
    //     _scrollController.position.maxScrollExtent - 200 &&
    //     !_isLoadingMore &&
    //     !provider.isLoadingExplore) {
    //   _loadMore();
    // }
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        !provider.isLoadingExplore &&
        provider.explorePagination != null &&
        provider.explorePagination!.currentPage <
            provider.explorePagination!.totalPages) {
      _loadMore();
    }
  }

  // Future<void> _loadMore() async {
  //   _isLoadingMore = true;
  //   _page++;
  //
  //   await context.read<SocialReelProvider>().loadExploreReels(page: _page);
  //
  //   _isLoadingMore = false;
  // }

  // Future<void> _loadMore() async {
  //   _isLoadingMore = true;
  //   _page++;
  //
  //   final provider = context.read<SocialReelProvider>();
  //
  //   await provider.loadExploreReels(
  //     page: _page,
  //     limit: 10, // ✅ ADD THIS
  //     search: provider.searchKeyword,
  //   );
  //
  //   _isLoadingMore = false;
  // }
  Future<void> _loadMore() async {
    if (_isLoadingMore) return;

    _isLoadingMore = true;
    _page++;

    final provider = context.read<SocialReelProvider>();

    await provider.loadExploreReels(
      page: _page,
      limit: 20,
      search: provider.searchKeyword,
    );

    _isLoadingMore = false;
  }
  // Future<void> _refresh() async {
  //   _page = 1;
  //   await context.read<SocialReelProvider>().loadExploreReels(page: 2, isRefresh: true);
  // }

  Future<void> _refresh() async {
    _page = 1;

    final provider = context.read<SocialReelProvider>();

    await provider.loadExploreReels(
      page: 1,
      limit: 20,

      search: provider.searchKeyword, // ✅ KEEP SEARCH
      isRefresh: true,
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Container(
  //     color: Colors.black,
  //     padding: EdgeInsets.only(top: 60.h),
  //     child: Consumer<SocialReelProvider>(
  //       builder: (context, provider, child) {
  //         final reels = provider.exploreReels;
  //
  //         // ✅ FIRST LOAD SHIMMER
  //         if (provider.isLoadingExplore && reels.isEmpty) {
  //           return const ExploreShimmer();
  //         }
  //
  //         if (provider.error != null) {
  //           return Center(
  //             child: Text(
  //               'Error loading',
  //               style: TextStyle(color: Colors.white),
  //             ),
  //           );
  //         }
  //
  //         return RefreshIndicator(
  //           onRefresh: _refresh,
  //           child: GridView.builder(
  //             controller: _scrollController,
  //             padding: EdgeInsets.only(bottom: 40.h),
  //             itemCount: reels.length + (provider.isLoadingExplore ? 6 : 0),
  //             gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  //               crossAxisCount: 3,
  //               crossAxisSpacing: 2,
  //               mainAxisSpacing: 2,
  //               childAspectRatio: 0.9,
  //             ),
  //             itemBuilder: (context, index) {
  //               // ✅ BOTTOM SHIMMER
  //               if (index >= reels.length) {
  //                 return const ShimmerBox();
  //               }
  //
  //               final reel = reels[index];
  //
  //               return ExploreReelCard(
  //                 reel: reel,
  //                 hasVideo: reel.videoUrl != null &&
  //                     reel.videoUrl.toString().isNotEmpty,
  //               );
  //             },
  //           ),
  //         );
  //       },
  //     ),
  //   );
  // }
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Column(
        children: [
          /// ✅ SEARCH BAR (same as image) comment for now please

          // Padding(
          //   padding: EdgeInsets.fromLTRB(16.w, 70.h, 16.w, 12.h),
          //   child: Container(
          //     height: 44.h, // ✅ exact height
          //     width: double.infinity,
          //     decoration: BoxDecoration(
          //       color: Colors.white.withOpacity(0.08),
          //       borderRadius: BorderRadius.circular(22.r), // ✅ exact radius
          //     ),
          //     child: Row(
          //       children: [
          //         SizedBox(width: 12.w),
          //
          //         /// ✅ PNG SEARCH ICON
          //         Image.asset(
          //           'assets/icons/social/search.png',
          //           width: 18.w,
          //           height: 18.w,
          //           fit: BoxFit.contain,
          //         ),
          //
          //         SizedBox(width: 10.w),
          //
          //         /// ✅ TEXT FIELD
          //         Expanded(
          //           child: TextField(
          //             controller: _searchController,
          //             style: TextStyle(
          //               color: Colors.white,
          //               fontSize: 14.sp,
          //             ),
          //             onSubmitted: (value) {
          //               _page = 1;
          //
          //               context.read<SocialReelProvider>().loadExploreReels(
          //                 page: 1,
          //                 limit: 20,
          //                 search: value,
          //                 isRefresh: true,
          //               );
          //             },
          //             decoration: InputDecoration(
          //               hintText: 'Search with Meta AI',
          //               hintStyle: TextStyle(
          //                 color: Colors.white54,
          //                 fontSize: 14.sp,
          //               ),
          //               border: InputBorder.none,
          //               isDense: true,
          //               contentPadding: EdgeInsets.zero,
          //             ),
          //           ),
          //         ),
          //
          //         SizedBox(width: 12.w),
          //       ],
          //     ),
          //   ),
          // ),
          /// ✅ GRID
          Expanded(
            child: Consumer<SocialReelProvider>(
              builder: (context, provider, child) {
                final reels = provider.exploreReels;

                // ✅ FIRST LOAD SHIMMER
                if (provider.isLoadingExplore && reels.isEmpty) {
                  return const ExploreShimmer();
                }

                if (provider.error != null) {
                  return Center(
                    child: Text(
                      'Error loading',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: GridView.builder(
                    shrinkWrap: true,
                    controller: _scrollController,
                    padding: EdgeInsets.only(bottom: 40.h, top: 70),
                    itemCount:
                        reels.length + (provider.isLoadingExplore ? 6 : 0),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 2,
                          mainAxisSpacing: 2,
                          childAspectRatio: 0.9,
                        ),
                    itemBuilder: (context, index) {
                      // ✅ BOTTOM SHIMMER
                      if (index >= reels.length) {
                        return const ShimmerBox();
                      }

                      final reel = reels[index];

                      // return ExploreReelCard(
                      //   reel: reel,
                      //   hasVideo: reel.videoUrl.toString().isNotEmpty,
                      // );
                      return ExploreReelCard(
                        reel: reel,
                        hasVideo: _hasVideoMedia(reel),
                        onTap: () =>
                            _navigateToSinglePost(context, reel, index, reels),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToSinglePost(
    BuildContext context,
    dynamic post,
    int index,
    List<dynamic> posts,
  ) async {
    if (post.realPostId == null) return;

    if (posts.length > 1) {
      final result = await context.push<Object?>(
        AppRoutes.socialPostsScroll,
        extra: {'posts': posts, 'initialIndex': index},
      );
      if (!context.mounted) return;
      context.read<SocialReelProvider>().applyReelEngagementUpdates(result);
    } else {
      unawaited(
        context.read<SocialReelProvider>().recordReelView(post.realPostId),
      );
      await context.push(
        '${AppRoutes.socialSinglePost}?postId=${post.realPostId}',
      );
    }
  }
}

// class ExploreShimmer extends StatelessWidget {
//   const ExploreShimmer({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return GridView.builder(
//       padding: const EdgeInsets.all(2),
//       itemCount: 12,
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 3,
//         crossAxisSpacing: 2,
//         mainAxisSpacing: 2,
//         childAspectRatio: 0.9,
//       ),
//       itemBuilder: (_, __) => const ShimmerBox(),
//     );
//   }
// }

class ExploreShimmer extends StatelessWidget {
  const ExploreShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.only(top: 70, bottom: 40), // ✅ SAME AS REAL GRID
      itemCount: 15,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
        childAspectRatio: 0.9, // ✅ MUST MATCH
      ),
      itemBuilder: (_, __) => const ShimmerBox(),
    );
  }
}

// class ShimmerBox extends StatelessWidget {
//   const ShimmerBox({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Shimmer.fromColors(
//       baseColor: const Color(0xFF2A2A2A),
//       highlightColor: const Color(0xFF3A3A3A),
//       child: Container(
//         color: Colors.grey,
//       ),
//     );
//   }
// }
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4), // ✅ SAME AS CARD
      child: Shimmer.fromColors(
        baseColor: const Color(0xFF2A2A2A),
        highlightColor: const Color(0xFF3A3A3A),
        child: Container(
          width: double.infinity,
          height: double.infinity, // ✅ FORCE EXACT SIZE
          color: Colors.grey.shade800,
        ),
      ),
    );
  }
}

/// Instagram-style masonry grid: alternating rows of 2 large + 3 small items
// class _ExploreMasonryGrid extends StatelessWidget {
//   const _ExploreMasonryGrid({required this.reels});
//
//   final List<dynamic> reels;
//
//   @override
//   Widget build(BuildContext context) {
//     const gap = 2.0;
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final screenWidth = constraints.maxWidth;
//         final halfGap = gap / 2;
//         // Row of 2: each item = (width - gap) / 2
//         final largeItemWidth = (screenWidth - gap) / 2;
//         // Row of 3: each item = (width - 2*gap) / 3
//         final smallItemWidth = (screenWidth - 2 * gap) / 3;
//         final largeAspect = 0.85;
//         final smallAspect = 0.9;
//
//         int index = 0;
//         final rows = <Widget>[];
//
//         while (index < reels.length) {
//           if (index + 2 <= reels.length) {
//             // Row of 2 large items
//             rows.add(
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   SizedBox(
//                     width: largeItemWidth,
//                     height: largeItemWidth / largeAspect,
//                     child: Padding(
//                       padding: EdgeInsets.only(right: halfGap, bottom: halfGap),
//                       child: ExploreReelCard(
//                         reel: reels[index],
//                         hasVideo: _hasVideo(reels[index]),
//                       ),
//                     ),
//                   ),
//                   SizedBox(
//                     width: largeItemWidth,
//                     height: largeItemWidth / largeAspect,
//                     child: Padding(
//                       padding: EdgeInsets.only(left: halfGap, bottom: halfGap),
//                       child: ExploreReelCard(
//                         reel: reels[index + 1],
//                         hasVideo: _hasVideo(reels[index + 1]),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//             index += 2;
//           } else if (index < reels.length) {
//             rows.add(
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   SizedBox(
//                     width: largeItemWidth,
//                     height: largeItemWidth / largeAspect,
//                     child: Padding(
//                       padding: EdgeInsets.only(right: halfGap, bottom: halfGap),
//                       child: ExploreReelCard(
//                         reel: reels[index],
//                         hasVideo: _hasVideo(reels[index]),
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: largeItemWidth),
//                 ],
//               ),
//             );
//             index += 1;
//           }
//
//           if (index + 3 <= reels.length) {
//             final rowHeight = smallItemWidth / smallAspect;
//             rows.add(
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   SizedBox(
//                     width: smallItemWidth,
//                     height: rowHeight,
//                     child: Padding(
//                       padding: EdgeInsets.only(right: halfGap, bottom: halfGap),
//                       child: ExploreReelCard(
//                         reel: reels[index],
//                         hasVideo: _hasVideo(reels[index]),
//                       ),
//                     ),
//                   ),
//                   SizedBox(
//                     width: smallItemWidth,
//                     height: rowHeight,
//                     child: Padding(
//                       padding: EdgeInsets.symmetric(
//                         horizontal: halfGap,
//                         vertical: halfGap,
//                       ),
//                       child: ExploreReelCard(
//                         reel: reels[index + 1],
//                         hasVideo: _hasVideo(reels[index + 1]),
//                       ),
//                     ),
//                   ),
//                   SizedBox(
//                     width: smallItemWidth,
//                     height: rowHeight,
//                     child: Padding(
//                       padding: EdgeInsets.only(left: halfGap, bottom: halfGap),
//                       child: ExploreReelCard(
//                         reel: reels[index + 2],
//                         hasVideo: _hasVideo(reels[index + 2]),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//             index += 3;
//           } else if (index < reels.length) {
//             final remaining = reels.length - index;
//             final widths = remaining == 1
//                 ? [smallItemWidth]
//                 : remaining == 2
//                     ? [smallItemWidth, smallItemWidth]
//                     : [smallItemWidth, smallItemWidth, smallItemWidth];
//             final rowHeight = smallItemWidth / smallAspect;
//             rows.add(
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: List.generate(remaining, (i) {
//                   return SizedBox(
//                     width: widths[i],
//                     height: rowHeight,
//                     child: Padding(
//                       padding: EdgeInsets.only(
//                         right: i < remaining - 1 ? halfGap : 0,
//                         bottom: halfGap,
//                         left: i > 0 ? halfGap : 0,
//                       ),
//                       child: ExploreReelCard(
//                         reel: reels[index + i],
//                         hasVideo: _hasVideo(reels[index + i]),
//                       ),
//                     ),
//                   );
//                 }),
//               ),
//             );
//             index = reels.length;
//           }
//         }
//
//         return SingleChildScrollView(
//           physics: const AlwaysScrollableScrollPhysics(),
//           padding: EdgeInsets.only(bottom: 24.h),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: rows,
//           ),
//         );
//       },
//     );
//   }
//
//   bool _hasVideo(dynamic reel) {
//     return reel.videoUrl != null && reel.videoUrl.toString().isNotEmpty;
//   }
// }

/// Explore card - media only, no text. Play icon top-right for videos.
class ExploreReelCard extends StatelessWidget {
  const ExploreReelCard({
    super.key,
    required this.reel,
    required this.hasVideo,
    required this.onTap, // ✅ ADD
  });

  final dynamic reel;
  final bool hasVideo;

  final VoidCallback onTap; // ✅ ADD

  @override
  Widget build(BuildContext context) {
    final videoUrls = _mediaUrls(reel.videoUrl);
    final imageUrls = _mediaUrls(reel.image);
    final coverUrls = _mediaUrls(reel.coverImage);
    final isAudioPost = AudioPostUtils.isAudioPost(
      songImage: reel.songImage as String?,
      postType: reel.postType as String?,
      songs: reel.songs as String?,
      videoUrls: videoUrls,
      imageUrls: imageUrls,
    );

    final videoUrl = videoUrls.isNotEmpty ? videoUrls.first : null;
    final displayImageUrl = isAudioPost
        ? (coverUrls.isNotEmpty
              ? coverUrls.first
              : (imageUrls.isNotEmpty ? imageUrls.first : null))
        : (_firstUsableImageUrl(coverUrls) ?? _firstUsableImageUrl(imageUrls));
    final showVideoBadge = hasVideo || videoUrl != null;

    return GestureDetector(
      onTap: onTap,
      // onTap: () {
      //   print("tappped explore reel ");
      //   ExploreReelDetailDialog.show(context, reel: reel);
      // },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4.r),
          color: const Color(0xFF2A2A2A),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: isAudioPost
                    ? _ExploreAudioTile(
                        imageUrl: displayImageUrl,
                        backgroundColor: AudioPostUtils.parseBackgroundColor(
                          reel.songImage as String?,
                        ),
                      )
                    : displayImageUrl != null
                    ? _ExploreNetworkImage(
                        imageUrl: displayImageUrl,
                        fallbackVideoUrl: videoUrl,
                      )
                    : videoUrl != null
                    ? _ExploreVideoThumbnail(videoUrl: videoUrl)
                    : const _ExploreMediaPlaceholder(),
              ),
              if (showVideoBadge)
                Positioned(
                  top: 6.h,
                  right: 6.w,
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.play_arrow,
                      size: 16.w,
                      color: Colors.white,
                    ),
                  ),
                ),

              /// ✅ VIEW COUNT (BOTTOM LEFT - INSTAGRAM STYLE)
              Positioned(
                left: 10.w,
                bottom: 6.h,
                child: Row(
                  children: [
                    Icon(
                      Icons.remove_red_eye_rounded,
                      size: 14.sp,
                      color: Colors.white,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      _formatCount(reel.viewCount ?? 0),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        shadows: [
                          Shadow(
                            blurRadius: 4,
                            color: Colors.black.withOpacity(0.8),
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}

class _ExploreNetworkImage extends StatelessWidget {
  const _ExploreNetworkImage({required this.imageUrl, this.fallbackVideoUrl});

  final String imageUrl;
  final String? fallbackVideoUrl;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _ExploreMediaPlaceholder(showIcon: false);
      },
      errorBuilder: (context, error, stackTrace) {
        final videoUrl = fallbackVideoUrl;
        if (videoUrl != null && videoUrl.isNotEmpty) {
          return _ExploreVideoThumbnail(videoUrl: videoUrl);
        }
        return const _ExploreMediaPlaceholder();
      },
    );
  }
}

class _ExploreVideoThumbnail extends StatelessWidget {
  const _ExploreVideoThumbnail({required this.videoUrl});

  final String videoUrl;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _loadExploreVideoThumbnail(videoUrl),
      builder: (context, snapshot) {
        final thumbnail = snapshot.data;
        if (thumbnail == null) {
          if (snapshot.connectionState == ConnectionState.done) {
            return const _ExploreMediaPlaceholder(
              icon: Icons.video_library_outlined,
            );
          }
          return const ShimmerBox();
        }

        return Image.memory(
          thumbnail,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          gaplessPlayback: true,
        );
      },
    );
  }
}

class _ExploreAudioTile extends StatelessWidget {
  const _ExploreAudioTile({required this.backgroundColor, this.imageUrl});

  final Color backgroundColor;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final image = imageUrl;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (image != null && image.isNotEmpty)
          Image.network(
            image,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return ColoredBox(color: backgroundColor);
            },
            errorBuilder: (context, error, stackTrace) {
              return ColoredBox(color: backgroundColor);
            },
          )
        else
          ColoredBox(color: backgroundColor),
        Center(
          child: Icon(Icons.mic_rounded, size: 36.sp, color: Colors.white),
        ),
      ],
    );
  }
}

class _ExploreMediaPlaceholder extends StatelessWidget {
  const _ExploreMediaPlaceholder({
    this.icon = Icons.image_not_supported,
    this.showIcon = true,
  });

  final IconData icon;
  final bool showIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey[800],
      alignment: Alignment.center,
      child: showIcon
          ? Icon(icon, size: 32.w, color: Colors.grey[600])
          : const SizedBox.shrink(),
    );
  }
}
