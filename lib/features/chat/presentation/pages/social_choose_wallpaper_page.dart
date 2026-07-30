import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Choose wallpaper gallery page
class SocialChooseWallpaperPage extends StatelessWidget {
  const SocialChooseWallpaperPage({super.key});

  static const _wallpaperPaths = [
    'assets/images/social/chat_wallpaper_road.webp',
    'assets/images/social/chat_wallpaper_mountains.webp',
    'assets/images/social/chat_wallpaper_flowers.webp',
    'assets/images/social/chat_wallpaper_space.webp',
    'assets/images/social/chat_wallpaper_waves.webp',
    // Duplicate waves wallpaper to match Figma layout (middle-right & bottom-left)
    'assets/images/social/chat_wallpaper_waves.webp',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(),
            SizedBox(height: 16.h),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: GridView.builder(
                  itemCount: _wallpaperPaths.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10.w,
                    mainAxisSpacing: 14.h,
                    childAspectRatio: 100.w / 150.h,
                  ),
                  itemBuilder: (context, index) {
                    final path = _wallpaperPaths[index];
                    return _WallpaperItem(imagePath: path);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(18.w, 24.h, 18.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 20.w,
              ),
            ),
          ),
          Expanded(
            child: Text(
              'Choose Wallpaper',
              textAlign: TextAlign.center,
              style: AppTypography.h3.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => context.pop(),
            child: Text(
              'Done',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF78B348),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WallpaperItem extends StatelessWidget {
  const _WallpaperItem({required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10.r),
      child: AspectRatio(
        aspectRatio: 100.w / 150.h,
        child: Image.asset(
          imagePath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: const Color(0xFF111111),
              child: const Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: Colors.white54,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
