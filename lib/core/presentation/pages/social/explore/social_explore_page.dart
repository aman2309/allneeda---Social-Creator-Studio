import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';

/// Explore page showing a grid of social reels
class SocialExplorePage extends StatefulWidget {
  const SocialExplorePage({super.key});

  @override
  State<SocialExplorePage> createState() => _SocialExplorePageState();
}

class _SocialExplorePageState extends State<SocialExplorePage> {
  @override
  void initState() {
    super.initState();
    // Load explore reels when the page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SocialReelProvider>().loadExploreReels();
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        top: true,
        bottom: false,
        child: Column(
          children: [
            _ExploreHeader(localizations: localizations),
            Expanded(child: _ExploreGrid()),
          ],
        ),
      ),
    );
  }
}

class _ExploreHeader extends StatelessWidget {
  const _ExploreHeader({required this.localizations});

  final AppLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
      child: Row(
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
                size: 20.w,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 20.w),
          Text(
            localizations.translate('dashboardTabExplore') ?? 'Explore',
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ExploreGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<SocialReelProvider>(
      builder: (context, provider, child) {
        if (provider.isLoadingExplore) {
          return Center(child: ThemedLoader(useLightColor: true));
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Error loading explore reels',
                  style: TextStyle(color: Colors.white),
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () => provider.loadExploreReels(),
                  child: Text('Retry'),
                ),
              ],
            ),
          );
        }

        final reels = provider.exploreReels;
        if (reels.isEmpty) {
          return Center(
            child: Text(
              'No reels found',
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 14.5.w, vertical: 24.h),
          child: Wrap(
            spacing: 6.w,
            runSpacing: 25.h,
            alignment: WrapAlignment.start,
            children: reels.map((reel) => _ExploreCard(reel: reel)).toList(),
          ),
        );
      },
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({required this.reel});

  final dynamic reel;

  @override
  Widget build(BuildContext context) {
    // Determine if it's a video or image post
    final hasVideo = reel.videoUrl != null && reel.videoUrl.isNotEmpty;
    final hasImage = reel.image != null && reel.image.isNotEmpty;

    // Get the display image (use cover image or first image)
    String? displayImageUrl;
    if (reel.coverImage != null && reel.coverImage.isNotEmpty) {
      displayImageUrl = reel.coverImage;
    } else if (hasImage && reel.image.isNotEmpty) {
      displayImageUrl = reel.image.first;
    }

    // Calculate height based on content type (alternating heights like before)
    final height = hasVideo ? 269.h : 214.h;

    return GestureDetector(
      onTap: () {
        // Handle card tap - this should show the full post popup
        // TODO: Implement full post popup with all actions
      },
      child: Container(
        width: 179.w,
        height: height,
        decoration: BoxDecoration(
          color: const Color(0xFFD9D9D9),
          borderRadius: BorderRadius.circular(10.r),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: displayImageUrl != null
                  ? Image.network(
                      displayImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[800],
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey[400],
                            size: 40.w,
                          ),
                        );
                      },
                    )
                  : Container(
                      color: Colors.grey[800],
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.grey[400],
                        size: 40.w,
                      ),
                    ),
            ),
            if (hasVideo)
              Center(
                child: Container(
                  width: 50.w,
                  height: 50.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.play_arrow,
                    size: 28.w,
                    color: Colors.black,
                  ),
                ),
              ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 85.5.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black, Colors.black.withValues(alpha: 0.0)],
                  ),
                ),
                padding: EdgeInsets.only(left: 13.w, bottom: 13.h, top: 33.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      reel.senderName ?? 'Unknown User',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 10.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                        height: 1.22,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      reel.title ?? reel.description ?? 'No title',
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 12.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        height: 1.22,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
