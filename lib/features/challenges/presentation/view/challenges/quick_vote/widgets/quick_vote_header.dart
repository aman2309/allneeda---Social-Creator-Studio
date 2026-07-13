import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuickVoteHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onMusicTap;
  final VoidCallback? onPreview;
  final VoidCallback? onClose;

  const QuickVoteHeader({
    super.key,
    this.title = "Quick Vote",
    this.onMusicTap,
    this.onPreview,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        /// Close Button
        GestureDetector(
          onTap: onClose ?? () => Navigator.pop(context),
          child: Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xff171717),
              border: Border.all(
                color: Colors.white.withOpacity(.10),
              ),
            ),
            child: const Icon(
              // Icons.close,
              Icons.arrow_back,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),

        SizedBox(width: 10.w),

        /// Title
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),





        /// Preview Button
        GestureDetector(
          onTap: onPreview,
          child: Container(

            height: 42,
            padding: EdgeInsets.symmetric(horizontal: 18.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22.r),
              border: Border.all(
                color: const Color(0xffFF2E88),
              ),
            ),

            alignment: Alignment.center,
            child: Text(
              "Preview",
              style: TextStyle(
                color: const Color(0xffFF2E88),
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        /// Music Button
        GestureDetector(
          onTap: onMusicTap,
          child: Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xff171717),
              border: Border.all(
                color: Colors.white.withOpacity(.10),
              ),
            ),
            child: const Icon(
              Icons.music_note_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }
}