import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../challenge_preview_model.dart';

class LocalChallengePreviewWidget extends StatelessWidget {
  final ChallengePreviewModel model;

  const LocalChallengePreviewWidget({
    super.key,
    required this.model,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 10.w,
      right: 78.w, // Action bar space
      bottom: 155.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// Title
          Text(
            model.title.isEmpty
                ? "Best local business review."
                : model.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 25.sp,
              height: 1.15,
            ),
          ),

          SizedBox(height: 8.h),
          if (model.caption.isNotEmpty)...[
            Text(
              model.caption,
              // maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: .95),
                fontSize: 17.sp,
                height: 1.45,
              ),
            ),

            SizedBox(height: 8.h),
          ],


          /// Duration
          Row(
            children: [

              Container(
                width: 5.w,
                height: 5.w,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),

              SizedBox(width: 10.w),

              Text(
                model.duration == 0
                    ? "Ends soon"
                    : "Ends in ${model.duration}day",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 13.sp,
                ),
              ),
            ],
          ),

          SizedBox(height: 22.h),

          Row(
            children: [

              Expanded(
                child: _ActionChip(
                  icon: Icons.card_giftcard,
                  title: "Reward",
                ),
              ),

              SizedBox(width: 10.w),

              Expanded(
                child: _ActionChip(
                  icon: Icons.menu_book_outlined,
                  title: "Rules",
                ),
              ),

              SizedBox(width: 10.w),

              Expanded(
                child: _ActionChip(
                  icon: null,
                  title: "16/100",
                ),
              ),
            ],
          ),

          SizedBox(height: 20.h),

          Container(
            width: double.infinity,
            height: 44.h,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: Colors.white24,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              "Submit your content",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData? icon;
  final String title;

  const _ActionChip({
    this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40.h,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.white24,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          if (icon != null) ...[
            Icon(
              icon,
              color: Colors.white,
              size: 14.sp,
            ),
            SizedBox(width: 6.w),
          ],

          Flexible(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}