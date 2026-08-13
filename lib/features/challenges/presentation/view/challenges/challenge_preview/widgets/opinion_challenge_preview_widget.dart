import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../challenge_preview_model.dart';

class OpinionChallengePreviewWidget extends StatelessWidget {
  final ChallengePreviewModel model;

  const OpinionChallengePreviewWidget({
    super.key,
    required this.model,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 22.w,
      right: 78.w, // Action bar space
      bottom: 155.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// Caption
          Text(
            model.caption.isEmpty
                ? "What's your opinion?"
                : model.caption,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 25.sp,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),

          SizedBox(height: 8.h),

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

          SizedBox(height: 28.h),

          Container(
            width: double.infinity,
            height: 40.h,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: Colors.white24,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              "Reply",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}