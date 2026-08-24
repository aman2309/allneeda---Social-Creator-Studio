import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../controllers/allneeda_studio_controller.dart';

class StudioHeader extends StatelessWidget {
  final String title;

  const StudioHeader({super.key, this.title = 'Allneeda studio'});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<AllneedaStudioController>();

    return GestureDetector(
      onTap: controller.toggleProfilePopup,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 64.h,
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(
          color: const Color(0xFF101010),
          borderRadius: BorderRadius.circular(32.r),
          border: Border.all(color: const Color(0xFF292929)),
        ),
        child: Row(
          children: [
            Image.asset(
              'assets/images/allneeda_studio/studio_logo.png',
              width: 42.w,
              height: 42.w,
              fit: BoxFit.contain,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ClipOval(
              child: Image.asset(
                'assets/images/allneeda_studio/profile.png',
                width: 42.w,
                height: 42.w,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
