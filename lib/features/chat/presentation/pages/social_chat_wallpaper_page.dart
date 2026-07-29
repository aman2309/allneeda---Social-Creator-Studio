import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

/// Chat wallpaper settings page
class SocialChatWallpaperPage extends StatefulWidget {
  const SocialChatWallpaperPage({super.key});

  @override
  State<SocialChatWallpaperPage> createState() =>
      _SocialChatWallpaperPageState();
}

class _SocialChatWallpaperPageState extends State<SocialChatWallpaperPage> {
  double _brightness = 0.4;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _HeaderSection(),
            SizedBox(height: 20.h),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ChatPreviewSection(
                      brightness: _brightness,
                      onBrightnessChanged: (value) {
                        setState(() {
                          _brightness = value;
                        });
                      },
                    ),
                    SizedBox(height: 20.h),
                    _InstructionText(),
                    SizedBox(height: 20.h),
                    _SelectFromGalleryButton(),
                    SizedBox(height: 20.h),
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
          SizedBox(width: 20.w),
          Text(
            'Chat Wallpaper',
            textAlign: TextAlign.center,
            style: AppTypography.h3.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 40.w),
        ],
      ),
    );
  }
}

class _ChooseWallpaperSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        context.push(AppRoutes.socialChooseWallpaper);
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(16.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 12.5.w, vertical: 16.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Choose a new Wallpaper',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                letterSpacing: 0.2,
                height: 1.4,
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 18.w,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatPreviewSection extends StatelessWidget {
  const _ChatPreviewSection({
    required this.brightness,
    required this.onBrightnessChanged,
  });

  final double brightness;
  final ValueChanged<double> onBrightnessChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 500.h,
      decoration: BoxDecoration(
        color: const Color(0xFF353536),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: Column(
          children: [
            _ChooseWallpaperSection(),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: Divider(color: Colors.white.withOpacity(0.4), height: 2.h),
            ),
            SizedBox(height: 10.h),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 181 / 401,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: Image.asset(
                      'assets/images/social/social_chat_wallpaper_phone_preview.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF111111),
                            image: DecorationImage(
                              image: const AssetImage(
                                'assets/images/social/chat_wallpaper_pattern.png',
                              ),
                              fit: BoxFit.cover,
                              repeat: ImageRepeat.repeat,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20.h),
            _BrightnessSlider(
              brightness: brightness,
              onChanged: onBrightnessChanged,
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

class _BrightnessSlider extends StatelessWidget {
  final double brightness;
  final ValueChanged<double> onChanged;

  const _BrightnessSlider({required this.brightness, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SvgPicture.asset(
            'assets/icons/social/chat_wallpaper_brightness_low.svg',
            width: 22.w,
            height: 22.w,
            colorFilter: ColorFilter.mode(
              Colors.white.withOpacity(0.9),
              BlendMode.srcIn,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: SizedBox(
              height: 4.h,
              // decoration: BoxDecoration(
              //   borderRadius: BorderRadius.circular(2.r),
              //   gradient: LinearGradient(
              //     colors: [AppColors.accentDark, AppColors.accentLight],
              //   ),
              // ),
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.accent,
                  inactiveTrackColor: Colors.white,
                  thumbColor: Colors.transparent,
                  overlayColor: Colors.transparent,
                  trackHeight: 4.h,
                  thumbShape: _CustomSliderThumb(thumbRadius: 8.r),
                ),
                child: Slider(value: brightness, onChanged: onChanged),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          SvgPicture.asset(
            'assets/icons/social/chat_wallpaper_brightness_high.svg',
            width: 22.w,
            height: 22.w,
            colorFilter: ColorFilter.mode(
              Colors.white.withOpacity(0.9),
              BlendMode.srcIn,
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomSliderThumb extends SliderComponentShape {
  final double thumbRadius;

  _CustomSliderThumb({required this.thumbRadius});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size(thumbRadius * 2, thumbRadius * 2);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    final Paint fillPaint = Paint()
      ..color = const Color(0xFFCF2027)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, thumbRadius, fillPaint);

    final Paint borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.w;
    canvas.drawCircle(center, thumbRadius, borderPaint);
  }
}

class _InstructionText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'To change your wallpaper for dark appearance, turn on Dark Mode.',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white.withOpacity(0.6),
            height: 1.5,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Set a custom wallpaper for each chat from Contact or Group Info > Wallpaper & Sound.',
          style: AppTypography.bodyMedium.copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white.withOpacity(0.6),
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _SelectFromGalleryButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        context.push(AppRoutes.socialChooseWallpaper);
      },
      child: Container(
        height: 61.h,
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(16.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Select Wallpaper from Gallery',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white.withOpacity(0.6),
                letterSpacing: 0.14,
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white.withOpacity(0.6),
              size: 18.w,
            ),
          ],
        ),
      ),
    );
  }
}
