import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

/// Music pill with semi-transparent background
class SocialMusicPill extends StatelessWidget {
  const SocialMusicPill({super.key, required this.title, this.onRemove});

  final String title;
  final VoidCallback? onRemove;

  static const String _musicNoteIconPath =
      'assets/icons/social/social_create_music_note.svg';
  static const String _closeIconPath =
      'assets/icons/social/social_create_close.svg';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(1000.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            _musicNoteIconPath,
            width: 20.w,
            height: 21.h,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            errorBuilder: (context, error, stackTrace) =>
                Icon(Icons.music_note, color: Colors.white, size: 20.w),
          ),
          SizedBox(width: 7.w),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              letterSpacing: 0.2,
              height: 1.4,
            ),
          ),
          SizedBox(width: 7.w),
          GestureDetector(
            onTap: onRemove,
            child: SvgPicture.asset(
              _closeIconPath,
              width: 18.w,
              height: 19.h,
              colorFilter: ColorFilter.mode(
                Colors.white.withValues(alpha: 0.7),
                BlendMode.srcIn,
              ),
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.close,
                color: Colors.white.withValues(alpha: 0.7),
                size: 18.w,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
