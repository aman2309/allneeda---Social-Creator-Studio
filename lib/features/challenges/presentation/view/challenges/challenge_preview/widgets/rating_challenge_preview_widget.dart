import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../challenge_preview_model.dart';

class RatingChallengePreviewWidget extends StatelessWidget {
  final ChallengePreviewModel model;

  const RatingChallengePreviewWidget({
    super.key,
    required this.model,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 22.w,
      right: 78.w, // action bar space
      bottom: 150.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// Caption (Main Heading)
          Text(
            model.caption.isEmpty
                ? "Rate my outfit."
                : model.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 30.sp,
              height: 1.15,
            ),
          ),

          SizedBox(height: 10.h),

          Text(
            "Rate and earn points.",
            style: TextStyle(
              color: Colors.white,
              fontSize: 17.sp,
              fontWeight: FontWeight.w400,
            ),
          ),

          SizedBox(height: 10.h),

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

          SizedBox(height: 34.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              5,
                  (_) => Icon(
                Icons.star_rounded,
                color: Colors.white,
                size: 54.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }
}