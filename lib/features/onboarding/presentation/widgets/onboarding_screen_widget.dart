import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/onboarding/presentation/widgets/page_indicator_widget.dart';

/// A single onboarding slide: a hero visual up top, a page indicator,
/// a title/description block, and a full-width call-to-action button.
class OnboardingScreenWidget extends StatelessWidget {
  const OnboardingScreenWidget({
    super.key,
    required this.hero,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.onNext,
    required this.onSkip,
    required this.currentPage,
    required this.totalPages,
    this.centerText = false,
  });

  final Widget hero;
  final String title;
  final String description;
  final String buttonLabel;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final int currentPage;
  final int totalPages;

  /// When true, the title/description are centered and sit just above the
  /// button instead of directly below the page indicator.
  final bool centerText;

  @override
  Widget build(BuildContext context) {
    final textBlock = Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: centerText
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Text(
            title,
            textAlign: centerText ? TextAlign.center : TextAlign.start,
            style: GoogleFonts.poppins(
              fontSize: 26.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            description,
            textAlign: centerText ? TextAlign.center : TextAlign.start,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: .6),
              height: 1.4,
            ),
          ),
        ],
      ),
    );

    return Column(
      children: [
        SizedBox(
          height: 420.h,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: hero),
              Positioned(
                top: 12.h,
                right: 20.w,
                child: _SkipButton(onTap: onSkip),
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),
        PageIndicatorWidget(currentPage: currentPage, totalPages: totalPages),
        SizedBox(height: 24.h),
        if (!centerText) textBlock,
        const Spacer(),
        if (centerText) textBlock,
        if (centerText) SizedBox(height: 24.h),
        Padding(
          padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
          child: SizedBox(
            width: double.infinity,
            height: 52.h,
            child: Material(
              borderRadius: BorderRadius.circular(26.r),
              child: InkWell(
                onTap: onNext,
                borderRadius: BorderRadius.circular(26.r),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26.r),
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFF3AA8FF),
                        Color(0xFF8A4DFF),
                        Color(0xFFFF2D78),
                      ],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        buttonLabel,
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: Colors.white.withValues(alpha: .24)),
          ),
          child: Text(
            'Skip',
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
