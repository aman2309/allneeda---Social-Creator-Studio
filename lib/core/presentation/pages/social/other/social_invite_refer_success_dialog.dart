import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class SocialInviteReferSuccessDialog extends StatelessWidget {
  const SocialInviteReferSuccessDialog({super.key});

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
              child: SizedBox(
                width: 150.w,
                height: 150.w,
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
                padding: EdgeInsets.only(bottom: 20.h, left: 10.w, right: 10.w),
                child: Text(
                  'Your referral request has been sent successfully .',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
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
