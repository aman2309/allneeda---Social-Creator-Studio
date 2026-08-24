import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PartnerProgramCard extends StatelessWidget {
  final String number;
  final String title;
  final String description;
  final String image;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback onTap;
  final bool showCreatorProgress;

  const PartnerProgramCard({
    super.key,
    required this.number,
    required this.title,
    required this.description,
    required this.image,
    required this.backgroundColor,
    required this.borderColor,
    required this.onTap,
    this.showCreatorProgress = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        height: showCreatorProgress ? 253.h : 150.h,
        padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(image, width: 60.w, height: 60.w),

            if (showCreatorProgress) ...[
              SizedBox(height: 8.h),
              const _CreatorProgress(),
              SizedBox(height: 14.h),
            ] else
              SizedBox(height: 12.h),
            Expanded(
              child: Row(
                // crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      // mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$number $title',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            height: 1.15,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFFA6A6A6),
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w400,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(width: 12.w),

                  Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 25.sp,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatorProgress extends StatelessWidget {
  const _CreatorProgress();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 38.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: const Color(0xFF092451),
            borderRadius: BorderRadius.circular(30.r),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: Colors.white,
                size: 15.sp,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  'Gain 500 followers to become a creator.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 10.h),

        Row(
          children: [
            Text(
              '200',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17.sp,
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(width: 7.w),

            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: SizedBox(
                  height: 8.h,
                  child: Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        color: const Color(0xFF2B2639),
                      ),
                      FractionallySizedBox(
                        widthFactor: 0.4,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF249CFF), Color(0xFFE91E9B)],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(width: 7.w),

            Text(
              '500',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17.sp,
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(width: 12.w),

            Container(
              width: 34.w,
              height: 34.w,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFF5574FF), Color(0xFFFF2D9B)],
                ),
              ),
              child: Text(
                '40%',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
