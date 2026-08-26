import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_create_page.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class SocialSoundDetailPage extends StatelessWidget {
  const SocialSoundDetailPage({
    super.key,
    this.soundTitle,
    this.creatorHandle,
    this.postCount,
    this.thumbnailPath,
  });

  final String? soundTitle;
  final String? creatorHandle;
  final int? postCount;
  final String? thumbnailPath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Navigation Bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              child: Row(
                children: [
                  // Back Button
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(1000.r),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.arrow_back,
                          size: 24.w,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 14.w),
                  // Search Bar
                  Expanded(
                    child: Container(
                      height: 40.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A2A),
                        borderRadius: BorderRadius.circular(100.r),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 23.w),
                      child: Row(
                        children: [
                          Icon(Icons.search, size: 24.w, color: Colors.white),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: TextField(
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 15.sp,
                                color: const Color(0xFF696969),
                              ),
                              decoration: InputDecoration(
                                hintText: 'Find related content',
                                hintStyle: AppTypography.bodyMedium.copyWith(
                                  fontSize: 15.sp,
                                  color: const Color(0xFF696969),
                                ),
                                border: InputBorder.none,
                                errorBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.h),

                    // Original Sound Section
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Thumbnail with Play Icon
                        Stack(
                          children: [
                            Container(
                              width: 73.w,
                              height: 73.w,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10.r),
                                color: Colors.white,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10.r),
                                child: Image.asset(
                                  thumbnailPath ??
                                      'assets/images/social/social_sound_thumbnail.webp',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: Colors.grey[800],
                                      child: Icon(
                                        Icons.music_note,
                                        size: 32.w,
                                        color: Colors.white,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            // Play Icon Overlay
                            Positioned.fill(
                              child: Center(
                                child: Transform.rotate(
                                  angle: 1.5708, // 90 degrees
                                  child: Icon(
                                    Icons.play_arrow,
                                    size: 26.w,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 10.w),
                        // Sound Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                soundTitle ?? 'Original Sound',
                                style: AppTypography.bodyLarge.copyWith(
                                  fontSize: 17.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              GestureDetector(
                                onTap: () {
                                  // Navigate to creator profile
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      creatorHandle ?? 'tomy100',
                                      style: AppTypography.bodyMedium.copyWith(
                                        fontSize: 11.sp,
                                        color: Colors.white,
                                        height: 1.4,
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      size: 12.w,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                '${postCount ?? 6} posts',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 11.sp,
                                  color: Colors.white.withValues(alpha: 0.5),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 20.h),

                    // Add to Favorites Button
                    Container(
                      width: double.infinity,
                      height: 40.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2A2A),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            // Handle add to favorites
                          },
                          borderRadius: BorderRadius.circular(10.r),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.bookmark_border,
                                size: 18.w,
                                color: Colors.white,
                              ),
                              SizedBox(width: 7.w),
                              Text(
                                'Add to Favorites',
                                style: AppTypography.bodyMedium.copyWith(
                                  fontSize: 15.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // Related Posts Grid
                    Text(
                      'Related Posts',
                      style: AppTypography.bodyLarge.copyWith(
                        fontSize: 16.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 15.h),

                    // Grid of 6 posts (3 columns, 2 rows)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 18.w,
                        mainAxisSpacing: 18.h,
                        childAspectRatio: 105 / 151,
                      ),
                      itemCount: 6,
                      itemBuilder: (context, index) {
                        final imagePaths = [
                          'assets/images/social/social_sound_post_1.webp',
                          'assets/images/social/social_sound_post_2.webp',
                          'assets/images/social/social_sound_post_3.webp',
                          'assets/images/social/social_sound_post_4.webp',
                          'assets/images/social/social_sound_post_5.webp',
                          'assets/images/social/social_sound_post_6.webp',
                        ];
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14.r),
                            child: Image.asset(
                              imagePaths[index],
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[800],
                                  child: Icon(
                                    Icons.image,
                                    size: 40.w,
                                    color: Colors.white.withValues(alpha: 0.5),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),

                    SizedBox(height: 30.h),
                  ],
                ),
              ),
            ),

            // Bottom Action Buttons
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
              child: Row(
                children: [
                  // Add to Story Button (White)
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SocialCreatePage(),
                          ),
                        );
                      },
                      child: Container(
                        height: 51.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.music_note,
                              size: 20.w,
                              color: Colors.black,
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              'Add to Story',
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 15.sp,
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  // Use Sound Button (Red)
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SocialCreatePage(),
                          ),
                        );
                      },
                      child: Container(
                        height: 51.h,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCF2027),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.videocam,
                              size: 20.w,
                              color: Colors.white,
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              'Use Sound',
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 15.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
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
