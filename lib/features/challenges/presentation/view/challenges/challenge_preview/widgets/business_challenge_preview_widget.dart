import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../challenge_preview_model.dart';

class BusinessChallengePreviewWidget extends StatelessWidget {
  final ChallengePreviewModel model;

  const BusinessChallengePreviewWidget({
    super.key,
    required this.model,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 10.w,
      right: 78.w, // Space for action bar
      bottom: 150.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// TITLE
          Text(
            model.title.isEmpty
                ? "Share your business."
                : model.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 25.sp,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),

          SizedBox(height: 8.h),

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
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          SizedBox(height: 30.h),

          Container(
            width: double.infinity,
            height: 42.h,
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
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}