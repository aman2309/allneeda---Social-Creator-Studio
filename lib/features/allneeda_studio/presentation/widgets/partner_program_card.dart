import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/allneeda_studio/presentation/widgets/creator_progress.dart';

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
              const CreatorProgress(),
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
