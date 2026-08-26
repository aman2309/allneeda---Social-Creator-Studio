import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/features/chat/presentation/pages/social_chat_detail_page.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  bool _isPhotoMode = true;
  bool _flashEnabled = false;
  bool _nightModeEnabled = false;
  bool _showPreview = false;
  final TextEditingController _captionController = TextEditingController();

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Camera preview background
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(color: Colors.black),
                child: Image.asset(
                  'assets/images/support/camera_preview.webp',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: const Color(0xFF1A1A1A),
                      child: Center(
                        child: Icon(
                          Icons.camera_alt,
                          size: 80.w,
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Dark overlay
            Positioned.fill(
              child: Container(color: Colors.black.withValues(alpha: 0.3)),
            ),
            // Content
            if (_showPreview)
              _buildPreviewScreen()
            else
              Column(
                children: [
                  // Top bar
                  _buildTopBar(),

                  // Top indicator
                  const Spacer(),
                  // Mode selector indicator (positioned at ~500px from top in design)
                  Container(
                    width: 99.w,
                    height: 6.h,
                    margin: EdgeInsets.only(bottom: 17.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ),
                  // Gallery thumbnails strip (positioned at ~523px from top in design)
                  _buildGalleryStrip(),
                  SizedBox(height: 40.h),
                  // Bottom controls
                  _buildBottomControls(),
                  SizedBox(height: 20.h),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 21.w, vertical: 18.h),
      child: Row(
        children: [
          // Close button
          GestureDetector(
            onTap: () {
              if (_showPreview) {
                setState(() {
                  _showPreview = false;
                  _captionController.clear();
                });
              } else {
                context.pop();
              }
            },
            child: Container(
              width: 26.w,
              height: 26.w,
              decoration: BoxDecoration(color: Colors.transparent),
              child: Image.asset(
                'assets/icons/support/camera_close_icon.webp',
                width: 26.w,
                height: 26.w,
                fit: BoxFit.contain,
                color: Colors.white,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.close, color: Colors.white, size: 26.w);
                },
              ),
            ),
          ),
          const Spacer(),

          GestureDetector(
            onTap: () {
              setState(() {
                _flashEnabled = !_flashEnabled;
              });
            },
            child: Container(
              width: 34.w,
              height: 34.w,
              padding: EdgeInsets.all(5.w),
              child: Image.asset(
                'assets/icons/support/camera_flash_icon.webp',
                width: 24.w,
                height: 24.w,
                fit: BoxFit.contain,
                color: Colors.white,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    _flashEnabled ? Icons.flash_on : Icons.flash_off,
                    color: Colors.white,
                    size: 24.w,
                  );
                },
              ),
            ),
          ),

          SizedBox(width: 12.w),
          // Night mode button
          GestureDetector(
            onTap: () {
              setState(() {
                _nightModeEnabled = !_nightModeEnabled;
              });
            },
            child: Container(
              width: 34.w,
              height: 34.w,
              padding: EdgeInsets.all(5.w),
              child: Image.asset(
                'assets/icons/support/camera_night_mode_icon.webp',
                width: 24.w,
                height: 24.w,
                fit: BoxFit.contain,
                color: Colors.white,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.nightlight_round,
                    color: Colors.white,
                    size: 24.w,
                  );
                },
              ),
            ),
          ),

          // Flash button
        ],
      ),
    );
  }

  Widget _buildGalleryStrip() {
    final thumbnails = [
      'assets/images/support/gallery_thumb_1.webp',
      'assets/images/support/gallery_thumb_2.webp',
      'assets/images/support/gallery_thumb_3.webp',
      'assets/images/support/gallery_thumb_4.webp',
      'assets/images/support/gallery_thumb_5.webp',
    ];

    return SizedBox(
      height: 80.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: thumbnails.length,
        itemBuilder: (context, index) {
          return Container(
            width: 80.w,
            height: 80.h,
            margin: EdgeInsets.only(left: index == 0 ? 0 : 12.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4.r),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1.w,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4.r),
              child: Image.asset(
                thumbnails[index],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFF2A2A2A),
                    child: Icon(
                      Icons.image,
                      size: 30.w,
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomControls() {
    return Column(
      children: [
        // Control buttons row (positioned at ~650px from top in design)
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Gallery button
              GestureDetector(
                onTap: () {
                  // Handle gallery open
                },
                child: Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/icons/support/camera_gallery_icon.webp',
                      width: 30.w,
                      height: 30.w,
                      fit: BoxFit.contain,
                      color: Colors.white,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.photo_library_outlined,
                          color: Colors.white,
                          size: 30.w,
                        );
                      },
                    ),
                  ),
                ),
              ),
              // Capture button
              GestureDetector(
                onTap: () {
                  setState(() {
                    _showPreview = true;
                  });
                },
                onLongPress: () {
                  // Handle video recording
                },
                child: Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black, width: 4.w),
                  ),
                  child: SvgPicture.asset(
                    'assets/icons/support/camera_capture_button.svg',
                    width: 40.w,
                    height: 40.w,
                    placeholderBuilder: (context) {
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ),
              // Flip camera button
              GestureDetector(
                onTap: () {
                  // Handle camera flip
                },
                child: Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/icons/support/camera_flip_icon.webp',
                      width: 30.w,
                      height: 30.w,
                      fit: BoxFit.contain,
                      color: Colors.white,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.flip_camera_ios_outlined,
                          color: Colors.white,
                          size: 30.w,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        // Mode selector (positioned at ~777px from top in design)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Video mode
            GestureDetector(
              onTap: () {
                setState(() {
                  _isPhotoMode = false;
                });
              },
              child: Text(
                'VIDEO',
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: !_isPhotoMode
                      ? const Color(0xFFFEA82F)
                      : Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ),
            SizedBox(width: 112.w),
            // Photo mode
            GestureDetector(
              onTap: () {
                setState(() {
                  _isPhotoMode = true;
                });
              },
              child: Text(
                'PHOTO',
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: _isPhotoMode
                      ? const Color(0xFFFEA82F)
                      : Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreviewScreen() {
    return Column(
      children: [
        // Top bar
        _buildTopBar(),
        const Spacer(),
        // Bottom section with caption input
        Padding(
          padding: EdgeInsets.only(left: 18.w, right: 18.w, bottom: 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Caption input field
              Container(
                height: 52.h,
                padding: EdgeInsets.symmetric(horizontal: 17.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A2A),
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/icons/support/camera_caption_icon.webp',
                      width: 24.w,
                      height: 24.w,
                      fit: BoxFit.contain,
                      color: Colors.white,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 24.w,
                        );
                      },
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: TextField(
                        controller: _captionController,
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                          height: 1.5,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Add a caption',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF696969),
                            height: 1.5,
                          ),
                          border: InputBorder.none,
                          errorBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15.5.h),
              // Bottom row with John Smith button and Send button
              Row(
                children: [
                  // John Smith button
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      'John Smith',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Send button
                  GestureDetector(
                    onTap: () {
                      // Navigate to SocialChatDetailPage
                      context.push(
                        AppRoutes.socialMessageDetail,
                        extra: SocialChatDetailArgs(
                          contactName: 'John Smith',
                          isOnline: true,
                        ),
                      );
                    },
                    child: Container(
                      width: 41.w,
                      height: 41.w,
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.dashboardPink,
                            AppColors.dashboardOrange,
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Image.asset(
                        'assets/icons/support/camera_send_icon.webp',
                        width: 24.w,
                        height: 24.w,
                        fit: BoxFit.contain,
                        color: Colors.white,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.send,
                            color: Colors.white,
                            size: 24.w,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
