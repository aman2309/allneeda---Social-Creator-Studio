import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../features/search/models/search_result_item.dart';
import '../../../../../features/search/providers/search_provider.dart';
import '../../../../../features/search/widgets/recent_search_widget.dart';
import '../../../../../features/search/widgets/result_tile_hashtag.dart';
import '../../../../../features/search/widgets/result_tile_sound.dart';
import '../../../../../features/search/widgets/result_tile_user.dart';
import '../../../../../features/search/widgets/result_tile_video.dart';
import '../../../../../features/search/widgets/search_bar_widget.dart';
import '../../../../../features/search/widgets/search_tabs.dart';
import '../../../../navigation/app_routes.dart';

class SocialSearchPage extends StatefulWidget {
  const SocialSearchPage({super.key});

  @override
  State<SocialSearchPage> createState() => _SocialSearchPageState();
}

class _SocialSearchPageState extends State<SocialSearchPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchProvider>().initSearch();
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      context.read<SearchProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Consumer<SearchProvider>(
                builder: (context, provider, _) {
                  return SearchBarWidget(
                    controller: provider.searchController,
                    onChanged: provider.onSearchChanged,
                    onSubmitted: (value) => provider.submitSearch(value),
                    onClear: () {
                      provider.searchController.clear();
                      provider.onSearchChanged('');
                    },
                    onBack: () => context.pop(),
                  );
                },
              ),
            ),
            // Filter chips (All / Users / Sounds / Videos) are always visible,
            // on the initial screen and during an active search.
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Consumer<SearchProvider>(
                builder: (context, provider, _) {
                  return SearchTabs(
                    activeType: provider.activeType,
                    onTypeChanged: provider.setActiveType,
                  );
                },
              ),
            ),
            Expanded(
              child: Consumer<SearchProvider>(
                builder: (context, provider, _) {
                  final query = provider.searchController.text.trim();

                  if (query.isEmpty) {
                    return _buildEmptyState(provider);
                  }

                  final hasResults = provider.activeType == 'all'
                      ? provider.allResults != null
                      : provider.currentTypeItems.isNotEmpty;

                  if (provider.isLoading && !hasResults) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white24),
                    );
                  }

                  if (provider.errorMessage != null) {
                    return _buildErrorState(provider.errorMessage!);
                  }

                  final isEmpty = provider.activeType == 'all'
                      ? (provider.allResults == null ||
                            _isAllResultEmpty(provider.allResults!))
                      : provider.currentTypeItems.isEmpty;

                  if (isEmpty && !provider.isLoading) {
                    return _buildNoResultsState(query);
                  }

                  return provider.activeType == 'all'
                      ? _buildAllResults(provider)
                      : _buildTypeResults(provider);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isAllResultEmpty(dynamic results) {
    return results.users.items.isEmpty &&
        results.videos.items.isEmpty &&
        results.sounds.items.isEmpty &&
        results.hashtags.items.isEmpty;
  }

  /// Shared 3-column video-card grid metrics (Figma: small gaps, ~0.68 ratio).
  SliverGridDelegate _videoGridDelegate() {
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      crossAxisSpacing: 8.w,
      mainAxisSpacing: 8.h,
      childAspectRatio: 0.68,
    );
  }

  /// Skeleton placeholders shaped like the video cards, shown while the
  /// "You may like" suggestions load on first open.
  Widget _buildVideoGridSkeleton({required int itemCount}) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: itemCount,
      gridDelegate: _videoGridDelegate(),
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Shimmer.fromColors(
            baseColor: const Color(0xFF1A1A1A),
            highlightColor: const Color(0xFF2A2A2A),
            child: Container(
              color: const Color(0xFF1A1A1A),
              alignment: Alignment.center,
              child: Icon(
                Icons.play_arrow_rounded,
                size: 32.w,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(SearchProvider provider) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        SizedBox(height: 12.h),
        RecentSearchWidget(
          items: provider.recentSearches,
          onSelected: provider.submitSearch,
          onDelete: provider.deleteRecent,
          onClearAll: provider.clearRecent,
        ),
        SizedBox(height: 24.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            "You may like",
            style: GoogleFonts.sora(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
            ),
          ),
        ),
        SizedBox(height: 16.h),
        if (provider.isLoadingSuggestions && provider.suggestions.isEmpty)
          // Skeleton matching the 3-column video cards while loading.
          _buildVideoGridSkeleton(itemCount: 9)
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: provider.suggestions.length,
            gridDelegate: _videoGridDelegate(),
            itemBuilder: (context, index) {
              final video = provider.suggestions[index];
              return ResultTileVideo(
                video: video,
                onTap: () => _onVideoTap(context, video),
              );
            },
          ),
        SizedBox(height: 40.h),
      ],
    );
  }

  Widget _buildNoResultsState(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64.w, color: Colors.white24),
          SizedBox(height: 16.h),
          Text(
            'No results found for "$query"',
            style: GoogleFonts.sora(color: Colors.white70, fontSize: 16.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: GoogleFonts.sora(color: Colors.white70, fontSize: 14.sp),
        ),
      ),
    );
  }

  Widget _buildAllResults(SearchProvider provider) {
    final results = provider.allResults;
    if (results == null) return const SizedBox.shrink();

    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        if (results.users.items.isNotEmpty) ...[
          _buildSectionHeader("Users", () => provider.setActiveType('users')),
          ...results.users.items.map(
            (user) => ResultTileUser(
              user: user,
              onTap: () => _onUserTap(context, user),
            ),
          ),
        ],
        if (results.videos.items.isNotEmpty) ...[
          _buildSectionHeader("Videos", () => provider.setActiveType('videos')),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: results.videos.items.length,
            gridDelegate: _videoGridDelegate(),
            itemBuilder: (context, index) {
              final video = results.videos.items[index];
              return ResultTileVideo(
                video: video,
                onTap: () => _onVideoTap(context, video),
              );
            },
          ),
        ],
        if (results.sounds.items.isNotEmpty) ...[
          _buildSectionHeader("Sounds", () => provider.setActiveType('sounds')),
          ...results.sounds.items.map(
            (sound) => ResultTileSound(
              sound: sound,
              onTap: () => provider.submitSearch(sound.song),
            ),
          ),
        ],
        if (results.hashtags.items.isNotEmpty) ...[
          _buildSectionHeader(
            "Hashtags",
            () => provider.setActiveType('hashtags'),
          ),
          ...results.hashtags.items.map(
            (hashtag) => ResultTileHashtag(
              hashtag: hashtag,
              onTap: () => provider.submitSearch(hashtag.hashtag),
            ),
          ),
        ],
        SizedBox(height: 40.h),
      ],
    );
  }

  Widget _buildTypeResults(SearchProvider provider) {
    final items = provider.currentTypeItems;

    if (provider.activeType == 'videos' || provider.activeType == 'live') {
      return GridView.builder(
        controller: _scrollController,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        itemCount: items.length + (provider.isLoadingMore ? 1 : 0),
        gridDelegate: _videoGridDelegate(),
        itemBuilder: (context, index) {
          if (index < items.length) {
            final video = items[index] as VideoResult;
            return ResultTileVideo(
              video: video,
              onTap: () => _onVideoTap(context, video),
            );
          }
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(color: Colors.white12),
            ),
          );
        },
      );
    }

    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      itemCount: items.length + (provider.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < items.length) {
          final item = items[index];
          if (item is UserResult) {
            return ResultTileUser(
              user: item,
              onTap: () => _onUserTap(context, item),
            );
          } else if (item is SoundResult) {
            return ResultTileSound(
              sound: item,
              onTap: () => provider.submitSearch(item.song),
            );
          } else if (item is HashtagResult) {
            return ResultTileHashtag(
              hashtag: item,
              onTap: () => provider.submitSearch(item.hashtag),
            );
          }
        }
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: CircularProgressIndicator(color: Colors.white12),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onSeeAll) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 14.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.sora(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          GestureDetector(
            onTap: onSeeAll,
            child: Text(
              "See all",
              style: GoogleFonts.sora(color: Colors.white54, fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }

  void _onUserTap(BuildContext context, UserResult user) {
    context.push(
      AppRoutes.socialUserProfile,
      extra: {
        'userId': user.userId.toString(),
        'userName': user.name,
        'userAvatar': user.userImage,
        'isOwnProfile': false,
      },
    );
  }

  void _onVideoTap(BuildContext context, VideoResult video) {
    context.push('${AppRoutes.socialSinglePost}?postId=${video.realPostId}');
  }
}
