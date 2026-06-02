import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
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

import 'package:shimmer/shimmer.dart';

import 'package:video_thumbnail/video_thumbnail.dart';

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
    return  Container(
      color: Colors.black,
      child:
      Column(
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
                      padding: EdgeInsets.only(bottom: 40.h,top: 70),
                      itemCount: reels.length + (provider.isLoadingExplore ? 6 : 0),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
                          hasVideo: reel.videoUrl.toString().isNotEmpty,
                          onTap: () => _navigateToSinglePost(
                            context,
                            reel,
                            index,
                            reels,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),)
          ]
      )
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

class _ExploreMasonryGrid extends StatelessWidget {
  const _ExploreMasonryGrid({required this.reels});

  final List<dynamic> reels;

  @override
  Widget build(BuildContext context) {
    const gap = 2.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        // ✅ Always 3 items per row
        final itemWidth = (width - (2 * gap)) / 3;

        return GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: 24.h),
          itemCount: reels.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, // ✅ ALWAYS 3
            crossAxisSpacing: gap,
            mainAxisSpacing: gap,
            childAspectRatio: 0.9, // adjust if needed
          ),
          itemBuilder: (context, index) {
            return ExploreReelCard(
              reel: reels[index],
              hasVideo: _hasVideo(reels[index]),
              onTap: () {

              },
            );
          },
        );
      },
    );
  }

  bool _hasVideo(dynamic reel) {
    return reel.videoUrl != null && reel.videoUrl.toString().isNotEmpty;
  }
}
/// Explore card - media only, no text. Play icon top-right for videos.
// class ExploreReelCard extends StatelessWidget {
//   const ExploreReelCard({
//     super.key,
//     required this.reel,
//     required this.hasVideo,
//     required this.onTap, // ✅ ADD
//
//   });
//
//   final dynamic reel;
//   final bool hasVideo;
//
//   final VoidCallback onTap; // ✅ ADD
//
//   Color? _parseHexColor(String? hex) {
//     if (hex == null || !hex.startsWith('#') || hex.length < 7) return null;
//     try {
//       return Color(int.parse(hex.replaceFirst('#', '0xFF')));
//     } catch (_) {
//       return null;
//     }
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     final isAudioPost = reel.songImage != null &&
//         reel.songImage!.startsWith('#') &&
//         reel.songImage!.length >= 7;
//
//     String? displayImageUrl;
//     if (!isAudioPost) {
//       if (reel.coverImage != null && reel.coverImage.isNotEmpty) {
//         displayImageUrl = reel.coverImage;
//       } else if (reel.image != null && reel.image.isNotEmpty) {
//         displayImageUrl = reel.image.first;
//       }
//     }
//
//     return GestureDetector(
//       onTap: onTap,
//       // onTap: () {
//       //   print("tappped explore reel ");
//       //   ExploreReelDetailDialog.show(context, reel: reel);
//       // },
//       child: Container(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(4.r),
//           color: const Color(0xFF2A2A2A),
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(4.r),
//           child: Stack(
//             fit: StackFit.expand,
//             children: [
//               Positioned.fill(
//                 child: isAudioPost
//                     ? Container(
//                         color: _parseHexColor(reel.songImage) ??
//                             Colors.grey.shade800,
//                         child: Center(
//                           child: Icon(
//                             Icons.mic_rounded,
//                             size: 36.sp,
//                             color: Colors.white,
//                           ),
//                         ),
//                       )
//                     : displayImageUrl != null
//                         ? Image.network(
//                             displayImageUrl,
//                             fit: BoxFit.cover,
//                             errorBuilder: (context, error, stackTrace) {
//                               return Container(
//                                 color: Colors.grey[800],
//                                 child: Icon(
//                                   Icons.image_not_supported,
//                                   size: 32.w,
//                                   color: Colors.grey[600],
//                                 ),
//                               );
//                             },
//                           )
//                         : Container(
//                             color: Colors.grey[800],
//                             child: Icon(
//                               Icons.image_not_supported,
//                               size: 32.w,
//                               color: Colors.grey[600],
//                             ),
//                           ),
//               ),
//               if (hasVideo)
//                 Positioned(
//                   top: 6.h,
//                   right: 6.w,
//                   child: Container(
//                     width: 24.w,
//                     height: 24.w,
//                     decoration: BoxDecoration(
//                       color: Colors.black.withOpacity(0.6),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(
//                       Icons.play_arrow,
//                       size: 16.w,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               /// ✅ VIEW COUNT (BOTTOM LEFT - INSTAGRAM STYLE)
//               Positioned(
//                 left: 10.w,
//                 bottom: 6.h,
//                 child: Row(
//                   children: [
//                     Icon(
//                       Icons.remove_red_eye_rounded,
//                       size: 14.sp,
//                       color: Colors.white,
//                     ),
//                     SizedBox(width: 8.w),
//                     Text(
//                       _formatCount(reel.viewCount ?? 0),
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 11.sp,
//                         fontWeight: FontWeight.w600,
//                         shadows: [
//                           Shadow(
//                             blurRadius: 4,
//                             color: Colors.black.withOpacity(0.8),
//                             offset: Offset(0, 1),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//   String _formatCount(int count) {
//     if (count >= 1000000) {
//       return '${(count / 1000000).toStringAsFixed(1)}M';
//     } else if (count >= 1000) {
//       return '${(count / 1000).toStringAsFixed(1)}K';
//     }
//     return count.toString();
//   }
// }

// import 'dart:io';
//
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:video_thumbnail/video_thumbnail.dart';

// class ExploreReelCard extends StatelessWidget {
//   final dynamic reel;
//   final bool hasVideo;
//   final VoidCallback? onTap;
//
//   const ExploreReelCard({
//     super.key,
//     required this.reel,
//     required this.hasVideo,
//     this.onTap,
//   });
//
//   bool _isValidUrl(String? url) {
//     if (url == null || url.isEmpty) return false;
//
//     return url.startsWith("http");
//   }
//
//   bool _isVideo(String url) {
//     final lower = url.toLowerCase();
//
//     return lower.endsWith('.mp4') ||
//         lower.endsWith('.mov') ||
//         lower.endsWith('.mkv') ||
//         lower.endsWith('.webm') ||
//         lower.contains(".mp4");
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     String imageUrl = '';
//     String videoUrl = '';
//     String coverImage = '';
//     int views = 0;
//
//     /// SAFE IMAGE
//     try {
//       final rawImage = reel.image;
//
//       if (rawImage is List && rawImage.isNotEmpty) {
//         imageUrl = rawImage.first.toString();
//       } else if (rawImage != null &&
//           rawImage.toString().isNotEmpty) {
//         imageUrl = rawImage.toString();
//       }
//     } catch (e) {
//       debugPrint("IMAGE ERROR => $e");
//     }
//
//     /// SAFE VIDEO
//     try {
//       final rawVideo = reel.videoUrl;
//
//       if (rawVideo is List && rawVideo.isNotEmpty) {
//         videoUrl = rawVideo.first.toString();
//       } else if (rawVideo != null &&
//           rawVideo.toString().isNotEmpty) {
//         videoUrl = rawVideo.toString();
//       }
//     } catch (e) {
//       debugPrint("VIDEO ERROR => $e");
//     }
//
//     /// SAFE COVER IMAGE
//     try {
//       coverImage =
//           (reel.coverImage ?? '').toString();
//     } catch (_) {}
//
//     /// SAFE WATCH TIME
//     try {
//       views = reel.watchTime ?? 0;
//     } catch (_) {
//       views = 0;
//     }
//
//     /// FINAL DISPLAY IMAGE
//     String finalImage = '';
//
//     /// PRIORITY 1 => COVER IMAGE
//     if (_isValidUrl(coverImage) &&
//         !_isVideo(coverImage)) {
//       finalImage = coverImage;
//     }
//
//     /// PRIORITY 2 => IMAGE
//     else if (_isValidUrl(imageUrl) &&
//         !_isVideo(imageUrl)) {
//       finalImage = imageUrl;
//     }
//
//     final bool isVideoPost =
//     _isValidUrl(videoUrl);
//
//     debugPrint("====== EXPLORE ITEM ======");
//     debugPrint("IMAGE => $imageUrl");
//     debugPrint("VIDEO => $videoUrl");
//     debugPrint("COVER => $coverImage");
//     debugPrint("FINAL => $finalImage");
//
//     return GestureDetector(
//       onTap: onTap,
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(4.r),
//         child: Container(
//           color: Colors.grey.shade900,
//           child: Stack(
//             fit: StackFit.expand,
//             children: [
//
//               /// IMAGE
//               if (finalImage.isNotEmpty)
//                 CachedNetworkImage(
//                   imageUrl: finalImage,
//                   fit: BoxFit.cover,
//
//                   memCacheWidth: 600,
//                   memCacheHeight: 600,
//
//                   fadeInDuration:
//                   const Duration(milliseconds: 150),
//
//                   placeholder: (context, url) {
//                     return Container(
//                       color: Colors.grey.shade900,
//                       child: Center(
//                         child: SizedBox(
//                           width: 18.w,
//                           height: 18.w,
//                           child:
//                           const CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white54,
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//
//                   errorWidget:
//                       (context, url, error) {
//                     debugPrint(
//                       "IMAGE LOAD FAILED => $url",
//                     );
//
//                     return _fallbackWidget(
//                       isVideo: isVideoPost,
//                     );
//                   },
//                 )
//
//               /// VIDEO THUMBNAIL
//               else if (isVideoPost)
//                 FutureBuilder<String?>(
//                   future: VideoThumbnail.thumbnailFile(
//                     video: videoUrl,
//                     imageFormat: ImageFormat.JPEG,
//                     quality: 75,
//                     maxWidth: 400,
//                   ),
//                   builder: (context, snapshot) {
//
//                     /// GENERATED THUMBNAIL
//                     if (snapshot.connectionState ==
//                         ConnectionState.done &&
//                         snapshot.hasData &&
//                         snapshot.data != null) {
//                       return Image.file(
//                         File(snapshot.data!),
//                         fit: BoxFit.cover,
//                       );
//                     }
//
//                     /// LOADING
//                     if (snapshot.connectionState ==
//                         ConnectionState.waiting) {
//                       return Container(
//                         color: Colors.grey.shade900,
//                         child: Center(
//                           child:
//                           CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white54,
//                           ),
//                         ),
//                       );
//                     }
//
//                     /// VIDEO FALLBACK
//                     return _fallbackWidget(
//                       isVideo: true,
//                     );
//                   },
//                 )
//
//               /// EMPTY MEDIA
//               else
//                 _fallbackWidget(
//                   isVideo: false,
//                 ),
//
//               /// PLAY ICON
//               if (isVideoPost)
//                 Positioned(
//                   top: 6.h,
//                   right: 6.w,
//                   child: Container(
//                     width: 24.w,
//                     height: 24.w,
//                     decoration: BoxDecoration(
//                       color:
//                       Colors.black.withOpacity(0.65),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(
//                       Icons.play_arrow,
//                       color: Colors.white,
//                       size: 16.sp,
//                     ),
//                   ),
//                 ),
//
//               /// VIEW COUNT
//               Positioned(
//                 left: 6.w,
//                 bottom: 6.h,
//                 child: Row(
//                   children: [
//                     Icon(
//                       Icons.remove_red_eye,
//                       color: Colors.white,
//                       size: 12.sp,
//                     ),
//                     SizedBox(width: 4.w),
//                     Text(
//                       views.toString(),
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 10.sp,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _fallbackWidget({
//     required bool isVideo,
//   }) {
//     return Container(
//       color: Colors.grey.shade900,
//       child: Center(
//         child: Icon(
//           isVideo
//               ? Icons.video_library_rounded
//               : Icons.image_not_supported,
//           color: Colors.white38,
//           size: 34.sp,
//         ),
//       ),
//     );
//   }
// }
class ExploreReelCard extends StatefulWidget {
  final dynamic reel;
  final bool hasVideo;
  final VoidCallback? onTap;

  const ExploreReelCard({
    super.key,
    required this.reel,
    required this.hasVideo,
    this.onTap,
  });

  @override
  State<ExploreReelCard> createState() =>
      _ExploreReelCardState();
}

class _ExploreReelCardState
    extends State<ExploreReelCard>
    with AutomaticKeepAliveClientMixin {

  static final Map<String, String> _thumbCache = {};

  String imageUrl = '';
  String videoUrl = '';
  String coverImage = '';
  int views = 0;

  String? thumbnailPath;
  bool isLoadingThumb = false;

  @override
  bool get wantKeepAlive => true;

  bool _isValidUrl(String? url) {
    if (url == null || url.isEmpty) return false;

    return url.startsWith("http");
  }

  bool _isVideo(String url) {
    final lower = url.toLowerCase();

    return lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.mkv') ||
        lower.endsWith('.webm') ||
        lower.contains(".mp4");
  }

  @override
  void initState() {
    super.initState();

    _setupMedia();
  }

  Future<void> _setupMedia() async {

    /// IMAGE
    try {
      final rawImage = widget.reel.image;

      if (rawImage is List &&
          rawImage.isNotEmpty) {
        imageUrl = rawImage.first.toString();
      } else if (rawImage != null &&
          rawImage.toString().isNotEmpty) {
        imageUrl = rawImage.toString();
      }
    } catch (_) {}

    /// VIDEO
    try {
      final rawVideo = widget.reel.videoUrl;

      if (rawVideo is List &&
          rawVideo.isNotEmpty) {
        videoUrl = rawVideo.first.toString();
      } else if (rawVideo != null &&
          rawVideo.toString().isNotEmpty) {
        videoUrl = rawVideo.toString();
      }
    } catch (_) {}

    /// COVER
    try {
      coverImage =
          (widget.reel.coverImage ?? '')
              .toString();
    } catch (_) {}

    /// VIEWS
    try {
      views = widget.reel.watchTime ?? 0;
    } catch (_) {
      views = 0;
    }

    /// THUMBNAIL CACHE
    if (videoUrl.isNotEmpty) {

      /// already cached
      if (_thumbCache.containsKey(videoUrl)) {
        thumbnailPath = _thumbCache[videoUrl];

        if (mounted) setState(() {});
        return;
      }

      isLoadingThumb = true;

      try {
        final thumb =
        await VideoThumbnail.thumbnailFile(
          video: videoUrl,
          imageFormat: ImageFormat.JPEG,
          quality: 75,
          maxWidth: 400,
        );

        if (thumb != null) {
          _thumbCache[videoUrl] = thumb;
          thumbnailPath = thumb;
        }
      } catch (e) {
        debugPrint(
          "THUMB ERROR => $e",
        );
      }

      isLoadingThumb = false;

      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    String finalImage = '';

    /// PRIORITY 1
    if (_isValidUrl(coverImage) &&
        !_isVideo(coverImage)) {
      finalImage = coverImage;
    }

    /// PRIORITY 2
    else if (_isValidUrl(imageUrl) &&
        !_isVideo(imageUrl)) {
      finalImage = imageUrl;
    }

    final bool isVideoPost =
    _isValidUrl(videoUrl);

    return GestureDetector(
      onTap: widget.onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4.r),
        child: Container(
          color: Colors.grey.shade900,
          child: Stack(
            fit: StackFit.expand,
            children: [

              /// IMAGE
              if (finalImage.isNotEmpty)
                CachedNetworkImage(
                  imageUrl: finalImage,
                  fit: BoxFit.cover,

                  memCacheWidth: 600,
                  memCacheHeight: 600,

                  fadeInDuration:
                  const Duration(
                    milliseconds: 100,
                  ),

                  placeholder:
                      (context, url) =>
                      Container(
                        color:
                        Colors.grey.shade900,
                      ),

                  errorWidget:
                      (_, __, ___) =>
                      _fallbackWidget(
                        isVideo:
                        isVideoPost,
                      ),
                )

              /// VIDEO THUMB
              else if (thumbnailPath != null)
                Image.file(
                  File(thumbnailPath!),
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                )

              /// THUMB LOADING
              else if (isLoadingThumb)
                  Container(
                    color: Colors.grey.shade900,
                    child: Center(
                      child:
                      SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child:
                        CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                  )

                /// FALLBACK
                else
                  _fallbackWidget(
                    isVideo: isVideoPost,
                  ),

              /// PLAY ICON
              if (isVideoPost)
                Positioned(
                  top: 6.h,
                  right: 6.w,
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      color: Colors.black
                          .withOpacity(0.65),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 16.sp,
                    ),
                  ),
                ),

              /// VIEWS
              Positioned(
                left: 6.w,
                bottom: 6.h,
                child: Row(
                  children: [
                    Icon(
                      Icons.remove_red_eye,
                      color: Colors.white,
                      size: 12.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      views.toString(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight:
                        FontWeight.w500,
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

  Widget _fallbackWidget({
    required bool isVideo,
  }) {
    return Container(
      color: Colors.grey.shade900,
      child: Center(
        child: Icon(
          isVideo
              ? Icons.video_library_rounded
              : Icons.image_not_supported,
          color: Colors.white38,
          size: 34.sp,
        ),
      ),
    );
  }
}