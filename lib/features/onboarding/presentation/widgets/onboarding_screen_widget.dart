import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';

/// Individual onboarding screen widget
class OnboardingScreenWidget extends StatelessWidget {
  const OnboardingScreenWidget({
    super.key,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.onNext,
  });

  final String title;
  final String description;

  /// Network image URL from API
  final String imageUrl;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Stack(
      children: [
        // Logo - positioned at top: 71.68.h (approximately)
        Positioned(
          left: 1.sw / 2 - 50.w,
          top: 71.68.h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(100.r),
                child: Image.asset(
                  'assets/images/logo_ellipse.webp',
                  width: 100,
                  height: 100,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 100.w,
                      height: 97.351.h,
                      decoration: const BoxDecoration(
                        color: AppColors.brandRed,
                        shape: BoxShape.circle,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        // Main image card - centered vertically and horizontally
        Positioned(
          left: 1.sw / 2 - 172.5.w,
          top: 1.sh / 2 - 148.h - 69.h, // calc(50% - 69px) from Figma
          child: Container(
            width: 345.w,
            height: 296.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4C4B4B).withValues(alpha: 0.19),
                  blurRadius: 26.9.r,
                  offset: Offset(3.w, 4.h),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20.r),
              child: imageUrl.startsWith('http')
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: Center(child: Icon(Icons.image, size: 100.w)),
                        );
                      },
                    )
                  : Container(
                      color: Colors.grey[300],
                      child: Center(child: Icon(Icons.image, size: 100.w)),
                    ),
            ),
          ),
        ),
        // Title - positioned at top: 532.h
        Positioned(
          left: 1.sw / 2 - 162.w,
          top: 532.h,
          child: SizedBox(
            width: 324.w,
            child: Text(
              title.toUpperCase(),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 22.382.sp,
                fontWeight: FontWeight.w800, // ExtraBold
                color: AppColors.lightBlack,
                height: 38 / 22.382,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
        // Description - positioned at top: 620.h
        Positioned(
          left: 1.sw / 2 - 172.5.w,
          top: 620.h,
          child: SizedBox(
            width: 345.w,
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500, // Medium
                color: Colors.black,
                height: 20.945 / 14,
              ),
            ),
          ),
        ),
        // Next button - positioned at top: 749.h
        Positioned(
          left: 1.sw / 2 - 166.w,
          top: 749.h,
          child: Container(
            width: 332.w,
            height: 47.h,
            decoration: BoxDecoration(
              color: AppColors.brandRed,
              borderRadius: BorderRadius.circular(41.864.r),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF8989).withValues(alpha: 0.25),
                  blurRadius: 13.7.r,
                  offset: Offset(2.w, 4.h),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onNext,
                borderRadius: BorderRadius.circular(41.864.r),
                child: Center(
                  child: Text(
                    localizations.onboardingNext,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold, // Bold (w700)
                      color: Colors.white,
                      height: 24.026 / 14,
                    ),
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
