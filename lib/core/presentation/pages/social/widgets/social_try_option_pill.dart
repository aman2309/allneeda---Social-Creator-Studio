import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

/// Try option pill button (same style as Photo/Video tabs, inside glass container)
class SocialTryOptionPill extends StatelessWidget {
  const SocialTryOptionPill({
    super.key,
    required this.text,
    this.isSelected = false,
    required this.onTap,
  });

  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 35.348.h,
        padding: EdgeInsets.symmetric(horizontal: 0, vertical: 0),
        decoration: isSelected
            ? BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                border: Border.all(color: Colors.white, width: 1.w),
                borderRadius: BorderRadius.circular(100.r),
              )
            : null,
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 0),
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 10.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
