import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/detail/details_widget/statistics_graph.dart';


class OpinionWidget extends StatelessWidget {
  const OpinionWidget({
    super.key,
    required this.replyCount,
    required this.onTapReplies,
  });

  final int replyCount;
  final VoidCallback onTapReplies;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        _ReplyCard(
          count: replyCount,
          onTap: onTapReplies,
        ),

        SizedBox(height: 28.h),

        Text(
          "Views statistics",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 26.sp,
          ),
        ),

        SizedBox(height: 20.h),

        const StatisticsGraphWidget(),
      ],
    );
  }
}
class _ReplyCard extends StatelessWidget {

  const _ReplyCard({
    required this.count,
    required this.onTap,
  });

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),

      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 18.w,
          vertical: 18.h,
        ),

        decoration: BoxDecoration(
          color: const Color(0xff171717),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: const Color(0xff2E2E2E),
          ),
        ),

        child: Row(
          children: [

            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                color: Colors.white,
                size: 30.sp,
              ),
            ),

            SizedBox(width: 16.w),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [

                  Text(
                    "$count replies",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 4.h),

                  Text(
                    "See all replies here",
                    style: GoogleFonts.poppins(
                      color: Colors.grey,
                      fontSize: 15.sp,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }
}