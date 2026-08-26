import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'studio_quick_access_card.dart';

class StudioQuickAccess extends StatelessWidget {
  const StudioQuickAccess({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick access',
          style: TextStyle(
            color: const Color(0xFFBDBDBD),
            fontSize: 15.sp,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 12.h),

        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8.w,
          mainAxisSpacing: 8.h,
          childAspectRatio: 0.92,
          children: const [
            StudioQuickAccessCard(
              title: 'Academy',
              image: 'assets/images/allneeda_studio/academy.png',
            ),
            StudioQuickAccessCard(
              title: 'Collaborate',
              image: 'assets/images/allneeda_studio/collaborate.png',
            ),
            StudioQuickAccessCard(
              title: 'Account\ncheck',
              image: 'assets/images/allneeda_studio/account_check.png',
            ),
            StudioQuickAccessCard(
              title: 'Promote',
              image: 'assets/images/allneeda_studio/promote.png',
            ),
            StudioQuickAccessCard(
              title: 'Schedule',
              image: 'assets/images/allneeda_studio/schedule.png',
            ),
            StudioQuickAccessCard(
              title: 'Cross\npost',
              image: 'assets/images/allneeda_studio/cross_post.png',
            ),
            StudioQuickAccessCard(
              title: 'Draft',
              image: 'assets/images/allneeda_studio/draft.png',
            ),
            StudioQuickAccessCard(
              title: 'Templates',
              image: 'assets/images/allneeda_studio/templates.png',
            ),
          ],
        ),
      ],
    );
  }
}
