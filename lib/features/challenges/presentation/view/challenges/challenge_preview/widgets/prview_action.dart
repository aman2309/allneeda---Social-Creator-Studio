import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PreviewActionBar extends StatelessWidget {
  const PreviewActionBar({super.key});

  Widget _button(
      String asset,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 48.w,
        height: 48.h,
        child: Center(
          child: SvgPicture.asset(
            asset,
            width: 30.w,
            height: 30.w,
          ),
        ),
      ),
    );
  }
  Widget _menuButton(
      String asset,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 30.w,
        height: 34.h,
        child: Center(
          child: SvgPicture.asset(
            asset,
            width: 20.w,
            height: 20.w,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 12.w,
      bottom: 100.h,
      child: Column(
        children: [

          _button(
            "assets/icons/social/feed/like.svg",
                () {},
          ),

          SizedBox(height: 18.h),

          _button(
            "assets/icons/social/feed/comment.svg",
                () {},
          ),

          SizedBox(height: 18.h),

          _button(
            "assets/icons/social/feed/reshare.svg",
                () {},
          ),

          SizedBox(height: 18.h),

          _button(
            "assets/icons/social/feed/share.svg",
                () {},
          ),

          SizedBox(height: 18.h),

          _button(
            "assets/icons/social/feed/saved.svg",
                () {},
          ),
          SizedBox(height: 18.h),

          _menuButton(
            "assets/icons/social/feed/menu.svg",
                () {},
          ),


        ],
      ),
    );
  }
}