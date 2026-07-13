import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class CreatePostTagPill extends StatelessWidget {
  const CreatePostTagPill({
    super.key,
    required this.label,
    required this.onRemove,
  });

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 41.h,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 0),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFF303030),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Person icon
          SvgPicture.asset(
            'assets/icons/social/add_user_icon.svg',
            width: 24.w,
            height: 24.h,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            errorBuilder: (context, error, stackTrace) =>
                Icon(Icons.person_add, color: Colors.white, size: 24.w),
          ),
          SizedBox(width: 7.w),
          // Label
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              letterSpacing: 0.2,
              height: 1.4,
            ),
          ),
          SizedBox(width: 7.w),
          // Close button
          GestureDetector(
            onTap: onRemove,
            child: SvgPicture.asset(
              'assets/icons/social/add_image_close.svg',
              width: 18.w,
              height: 19.h,
              colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
              errorBuilder: (context, error, stackTrace) =>
                  Icon(Icons.close, color: Colors.white, size: 18.w),
            ),
          ),
        ],
      ),
    );
  }
}
