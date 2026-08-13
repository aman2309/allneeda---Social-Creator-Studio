import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class InviteReferSuccessDialog extends StatelessWidget {
  const InviteReferSuccessDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 22.w),
      child: Container(
        height: 213.h,
        decoration: BoxDecoration(
          color: const Color(0xFF00B545), // Green background
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Checkmark icon
            Positioned(
              top: 0,
              child: Container(
                width: 150.w,
                height: 150.w,
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 8.8.r,
                      offset: Offset(0, 7.h),
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/images/dialogs/creator_success_check_3d.png',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback to a simple checkmark icon if image doesn't exist
                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check,
                        size: 80.w,
                        color: const Color(0xFF00B545),
                      ),
                    );
                  },
                ),
              ),
            ),
            // Success message
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: EdgeInsets.only(bottom: 20.h),
                child: Text(
                  'Your referral request has been sent successfully .',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        offset: Offset(0, 4.h),
                        blurRadius: 4.r,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
