import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/home/dashboard_page.dart';


class QuickVoteOverlay extends StatelessWidget {
  const QuickVoteOverlay({
    super.key,
    required this.reel,
    required this.onVoteTap,
  });

  final DashboardFeedItemData reel;
  final VoidCallback onVoteTap;

  @override
  Widget build(BuildContext context) {
    final options = reel.options ?? [];

    final totalVotes = options.fold<int>(
      0,
          (sum, e) => sum + (e.voteCount ?? 0),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [

        /// Question
        Text(
          reel.question ?? "",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),
        ),

        SizedBox(height: 4.h),
        Text(
          reel.captionKey,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 13.sp,
          ),
        ),

        SizedBox(height: 5.h),

        if (reel.expiresAt != null)
          Text(
            "Ends Soon",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13.sp,
            ),
          ),

        SizedBox(height: 5.h),

        GestureDetector(
          onTap: onVoteTap,
          child: Container(
            width: 80,
            height: 38.h,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.12),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: Colors.white24,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              "Vote",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),

        SizedBox(height: 8.h),

        ...List.generate(options.length, (index) {
          final option = options[index];

          final voteCount = option.voteCount ?? 0;

          final percent = totalVotes == 0
              ? 0.0
              : (voteCount / totalVotes);

          Color progressColor;
          IconData icon;

          if (index == 0) {
            progressColor = const Color(0xff45D35C);
            icon = Icons.check;
          } else if (index == 1) {
            progressColor = const Color(0xffFF4D4F);
            icon = Icons.close;
          } else {
            progressColor = Colors.grey;
            icon = Icons.more_horiz;
          }

          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Column(
              children: [

                /// Top Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [

                    Container(
                      width: 25.w,
                      height: 25.w,
                      decoration: BoxDecoration(
                        color: progressColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        color: Colors.white,
                        size: 14.sp,
                      ),
                    ),

                    SizedBox(width: 8.w),

                    Expanded(
                      child: Text(
                        option.text ?? "",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    SizedBox(
                      width: 65.w,
                      child: Text(
                        "${(percent * 100).round()}%",
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 5.h),

                Row(
                  children: [

                    SizedBox(width: 33.w),

                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20.r),
                        child: LinearProgressIndicator(
                          value: percent.clamp(0.0, 1.0),
                          minHeight: 5.h,
                          backgroundColor: Colors.white,
                          valueColor: AlwaysStoppedAnimation(progressColor),
                        ),
                      ),
                    ),

                    SizedBox(width: 1.w),

                    SizedBox(
                      width: 65.w,
                      child: Text(
                        "$voteCount votes",
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}