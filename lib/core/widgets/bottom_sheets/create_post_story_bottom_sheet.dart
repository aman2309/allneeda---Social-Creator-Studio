import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

/// Bottom sheet for selecting between Create Post and Create Story
class CreatePostStoryBottomSheet extends StatelessWidget {
  const CreatePostStoryBottomSheet({
    super.key,
    required this.onPostSelected,
    required this.onStorySelected,
    this.showStoryOption = true,
  });

  final VoidCallback onPostSelected;
  final VoidCallback onStorySelected;
  final bool showStoryOption;

  /// Static method to show the bottom sheet
  static Future<void> show(
    BuildContext context, {
    VoidCallback? onPostSelected,
    VoidCallback? onStorySelected,
    bool showStoryOption = true,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => CreatePostStoryBottomSheet(
        showStoryOption: showStoryOption,
        onPostSelected: () {
          Navigator.of(context).pop();
          onPostSelected?.call();
        },
        onStorySelected: () {
          Navigator.of(context).pop();
          onStorySelected?.call();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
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
          SizedBox(height: 15.h),
          // Create Post option
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 13.w),
            child: GestureDetector(
              onTap: onPostSelected,
              child: Container(
                width: 367.w,
                height: 60.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF353536),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  children: [
                    SizedBox(width: 21.w),
                    SvgPicture.asset(
                      'assets/icons/social/create_post_video_icon.svg',
                      width: 18.w,
                      height: 18.h,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.video_library,
                        color: Colors.white,
                        size: 18.w,
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Text(
                      'Create Post',
                      style: GoogleFonts.poppins(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        letterSpacing: 0.2,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (showStoryOption) ...[
            SizedBox(height: 10.h),
            // Create Story option
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 13.w),
              child: GestureDetector(
                onTap: onStorySelected,
                child: Container(
                  width: 367.w,
                  height: 60.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF353536),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 21.w),
                      SvgPicture.asset(
                        'assets/icons/social/create_story_icon.svg',
                        width: 18.w,
                        height: 18.h,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.person, color: Colors.white, size: 18.w),
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        'Create Story',
                        style: GoogleFonts.poppins(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                          letterSpacing: 0.2,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          SizedBox(height: 20.h),
        ],
      ),
    );
  }
}
