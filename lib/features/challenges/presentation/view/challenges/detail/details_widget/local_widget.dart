import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/detail/details_widget/statistics_graph.dart';

class LocalWidget extends StatelessWidget {
  const LocalWidget({
    super.key,
    required this.submissionCount,
    required this.winnerSelected,
    required this.onTapSubmission,
  });

  final int submissionCount;
  final bool winnerSelected;
  final VoidCallback onTapSubmission;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        _SubmissionCard(
          submissionCount: submissionCount,
          onTap: onTapSubmission,
        ),

        SizedBox(height: 18.h),

        if (winnerSelected)
          _WinnerCard(),

        SizedBox(height: 30.h),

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
class _SubmissionCard extends StatelessWidget {

  const _SubmissionCard({
    required this.submissionCount,
    required this.onTap,
  });

  final int submissionCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),

      child: Container(
        padding: EdgeInsets.all(18.w),

        decoration: BoxDecoration(
          color: const Color(0xff171717),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: const Color(0xff303030),
          ),
        ),

        child: Row(
          children: [

            Container(
              width: 52.w,
              height: 52.w,
              decoration: BoxDecoration(
                color: const Color(0xff242424),
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Icon(
                Icons.folder_open_outlined,
                color: Colors.white,
                size: 28.sp,
              ),
            ),

            SizedBox(width: 16.w),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [

                  Text(
                    "$submissionCount submissions",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 20.sp,
                    ),
                  ),

                  SizedBox(height: 4.h),

                  Text(
                    "See all submissions here",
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
class _WinnerCard extends StatelessWidget {

  @override
  Widget build(BuildContext context) {

    return Container(

      padding: EdgeInsets.symmetric(
        horizontal: 18.w,
        vertical: 18.h,
      ),

      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: const Color(0xff303030),
        ),
      ),

      child: Row(
        children: [

          Icon(
            Icons.emoji_events,
            color: Colors.amber,
            size: 30.sp,
          ),

          SizedBox(width: 14.w),

          Expanded(
            child: Text(
              "Winner Selected",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 19.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 26.sp,
          ),
        ],
      ),
    );
  }
}
