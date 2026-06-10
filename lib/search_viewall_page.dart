import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/explore_detail_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/explore/social_search_page.dart';
import 'package:provider/provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:shimmer/shimmer.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';

final Map<String, Uint8List> _thumbCache = {};

Future<Uint8List?> _getThumb(String url) async {
  try {
    if (url.isEmpty) return null;

    if (_thumbCache.containsKey(url)) return _thumbCache[url];

    final data = await VideoThumbnail.thumbnailData(
      video: url,
      imageFormat: ImageFormat.JPEG,
      maxWidth: 300,
      quality: 75,
    );

    if (data != null) _thumbCache[url] = data;
    return data;
  } catch (e) {
    print("❌ THUMB ERROR: $e");
    return null;
  }
}

class SearchViewAllPage extends StatefulWidget {
  final String type;

  const SearchViewAllPage({super.key, required this.type});

  @override
  State<SearchViewAllPage> createState() => _SearchViewAllPageState();
}

class _SearchViewAllPageState extends State<SearchViewAllPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    _debounce?.cancel();

    final query = _searchController.text.trim();

    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;

      context.read<SocialReelProvider>().loadSearchHomeData(query);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Column(
          children: [
            /// 🔥 HEADER
            // Padding(
            //   padding: EdgeInsets.all(16.w),
            //   child: Row(
            //     children: [
            //       GestureDetector(
            //         onTap: () => Navigator.pop(context),
            //         child: Icon(Icons.arrow_back, color: Colors.white),
            //       ),
            //       SizedBox(width: 12.w),
            //       Text(
            //         widget.type == "videos" ? "All Videos" : "All Live",
            //         style: AppTypography.h3.copyWith(
            //           color: Colors.white,
            //           fontSize: 18.sp,
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
            /// 🔥 SEARCH BAR (NEW)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w,vertical: 8),
              child: SearchHeader(controller: _searchController),
            ),


            /// 🔥 GRID
            Expanded(
              child: Consumer<SocialReelProvider>(
                builder: (context, provider, _) {
                  final data = provider.searchResults;

                  final list = widget.type == "videos"
                      ? data?.videos ?? []
                      : data?.live ?? [];

                  if (list.isEmpty) {
                    return Center(
                      child: Text(
                        "No data found",
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10.w,
                      mainAxisSpacing: 12.h,
                      childAspectRatio: 0.65,
                    ),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final item = list[i];
                      // final videoUrl =
                      // (item.videoUrl ?? "").toString().trim();

                      String videoUrl = "";

                      if (item.videoUrl.isNotEmpty) {
                        videoUrl = item.videoUrl.first.toString();
                      } else {
                        videoUrl = (item.videoUrl ?? "").toString();
                      }

                      videoUrl = videoUrl.replaceAll("[", "").replaceAll("]", "").trim();

                      print("🎯 FINAL VIDEO URL: $videoUrl");

                      // return _VideoCard(videoUrl: videoUrl);
                      return _VideoCard(
                        videoUrl: videoUrl,
                        // onTap: () => ExploreReelDetailDialog.show(
                        //   context,
                        //   reel: item,
                        // ),
                        onTap: () => _navigateToSinglePost(
                          context,
                          item,
                          i,
                          list,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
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

// class _VideoCard extends StatelessWidget {
//   final String videoUrl;
//
//   const _VideoCard({required this.videoUrl});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         if (videoUrl.isEmpty) return;
//
//         /// 👉 yaha apna video player open karo
//         print("PLAY VIDEO: $videoUrl");
//       },
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(12.r),
//         child: Stack(
//           children: [
//             /// 🔥 THUMBNAIL / SHIMMER
//             Positioned.fill(
//               child: videoUrl.isEmpty
//                   ? _errorUI()
//                   : (_thumbCache.containsKey(videoUrl)
//                   ? Image.memory(
//                 _thumbCache[videoUrl]!,
//                 fit: BoxFit.cover,
//               )
//                   : FutureBuilder<Uint8List?>(
//                 future: _getThumb(videoUrl),
//                 builder: (context, snap) {
//                   if (snap.connectionState ==
//                       ConnectionState.waiting) {
//                     return _shimmer();
//                   }
//
//                   if (snap.hasData) {
//                     return Image.memory(
//                       snap.data!,
//                       fit: BoxFit.cover,
//                     );
//                   }
//
//                   return _errorUI();
//                 },
//               )),
//             ),
//
//             /// ▶️ PLAY BUTTON
//             Center(
//               child: Icon(
//                 Icons.play_circle_fill,
//                 color: Colors.white,
//                 size: 45.w,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   /// 🔥 SHIMMER UI
//   Widget _shimmer() {
//     return Shimmer.fromColors(
//       baseColor: const Color(0xFF2A2A2A),
//       highlightColor: const Color(0xFF3A3A3A),
//       child: Container(color: Colors.grey),
//     );
//   }
//
//   /// ❌ ERROR UI
//   Widget _errorUI() {
//     return Container(
//       color: Colors.grey[900],
//       child: Icon(
//         Icons.play_circle_outline,
//         color: Colors.white,
//         size: 40.w,
//       ),
//     );
//   }
// }
class _VideoCard extends StatelessWidget {
  final String videoUrl;
  final VoidCallback onTap;

  const _VideoCard({
    required this.videoUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    print("📸 THUMB REQUEST FOR: $videoUrl");

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Stack(
          children: [
            Positioned.fill(
              child: videoUrl.isEmpty
                  ? _errorUI()
                  : (_thumbCache.containsKey(videoUrl)
                  ? Image.memory(
                _thumbCache[videoUrl]!,
                fit: BoxFit.cover,
              )
                  : FutureBuilder<Uint8List?>(
                future: _getThumb(videoUrl),
                builder: (context, snap) {
                  if (snap.connectionState ==
                      ConnectionState.waiting) {
                    return _shimmer();
                  }

                  if (snap.hasData && snap.data != null) {
                    print("✅ THUMB LOADED");

                    return Image.memory(
                      snap.data!,
                      fit: BoxFit.cover,
                    );
                  }

                  print("❌ THUMB FAILED");

                  return _errorUI();
                },
              )),
            ),

            /// ▶️ PLAY ICON
            Center(
              child: Icon(
                Icons.play_circle_fill,
                color: Colors.white,
                size: 45.w,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _shimmer() {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF2A2A2A),
      highlightColor: const Color(0xFF3A3A3A),
      child: Container(color: Colors.grey),
    );
  }

  Widget _errorUI() {
    return Container(
      color: Colors.grey[900],
      child: Icon(
        Icons.play_circle_outline,
        color: Colors.white,
        size: 40.w,
      ),
    );
  }
}