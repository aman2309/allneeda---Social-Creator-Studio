import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:mr_amani_customer_app/core/presentation/pages/home/dashboard_page.dart';

class VsChallengeOverlay extends StatelessWidget {
  const VsChallengeOverlay({
    super.key,
    required this.reel,
    required this.onVoteTap,
  });

  final DashboardFeedItemData reel;
  final VoidCallback onVoteTap;

  @override
  Widget build(BuildContext context) {
    final item1 = reel.vsItem1;
    final item2 = reel.vsItem2;

    if (item1 == null || item2 == null) {
      return const SizedBox();
    }

    final vote1 = item1.voteCount;
    final vote2 = item2.voteCount;

    final totalVotes = vote1 + vote2;

    final percent1 =
    totalVotes == 0 ? 0.0 : vote1 / totalVotes;

    final percent2 =
    totalVotes == 0 ? 0.0 : vote2 / totalVotes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [

        /// Title
        Text(
          "${item1.title} vs ${item2.title}",
          style: TextStyle(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
          ),
        ),

        SizedBox(height: 6.h),

        /// Caption
        if ((reel.captionKey).isNotEmpty)
          Text(
            reel.captionKey,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13.sp,
            ),
          ),

        SizedBox(height: 8.h),

        if (reel.expiresAt != null)
          Row(
            children: [

              const Icon(
                Icons.access_time_rounded,
                color: Colors.white70,
                size: 16,
              ),

              SizedBox(width: 6.w),

              Text(
                _timeLeft(reel.expiresAt!),
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13.sp,
                ),
              ),
            ],
          ),

        SizedBox(height: 14.h),

        GestureDetector(
          onTap: onVoteTap,
          child: Container(
            width: 82.w,
            height: 38.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: Colors.white24,
              ),
            ),
            child: Text(
              "Vote",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 17.sp,
              ),
            ),
          ),
        ),

        SizedBox(height: 14.h),

        _voteRow(
          image: item1.image,
          title: item1.title,
          percent: percent1,
          voteCount: vote1,
          progressColor: const Color(0xff45D35C),
        ),

        SizedBox(height: 6.h),

        _voteRow(
          image: item2.image,
          title: item2.title,
          percent: percent2,
          voteCount: vote2,
          progressColor: const Color(0xffFF4D4F),
        ),
      ],
    );
  }
  Widget _voteRow({
    required String image,
    required String title,
    required double percent,
    required int voteCount,
    required Color progressColor,
  }) {
    return Column(
      children: [

        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            ClipOval(
              child: CachedNetworkImage(
                imageUrl: image,
                width: 34.w,
                height: 34.w,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  width: 34.w,
                  height: 34.w,
                  color: Colors.white10,
                ),
                errorWidget: (_, __, ___) => Container(
                  width: 34.w,
                  height: 34.w,
                  color: Colors.white10,
                  child: Icon(
                    Icons.image,
                    color: Colors.white54,
                    size: 16.sp,
                  ),
                ),
              ),
            ),

            SizedBox(width: 10.w),

            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            SizedBox(
              width: 70.w,
              child: Text(
                "${(percent * 100).round()}%",
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 6.h),

        Row(
          children: [

            SizedBox(width: 44.w),

            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30.r),
                child: LinearProgressIndicator(
                  value: percent.clamp(0.0, 1.0),
                  minHeight: 6.h,
                  backgroundColor: Colors.white,
                  valueColor:
                  AlwaysStoppedAnimation(progressColor),
                ),
              ),
            ),

            SizedBox(width: 8.w),

            SizedBox(
              width: 70.w,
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
    );
  }

  String _timeLeft(String expiry) {
    try {
      final end = DateTime.parse(expiry).toLocal();
      final now = DateTime.now();

      final diff = end.difference(now);

      if (diff.isNegative) {
        return "Ended";
      }

      if (diff.inDays > 0) {
        return "Ends in ${diff.inDays}d";
      }

      if (diff.inHours > 0) {
        return "Ends in ${diff.inHours}h";
      }

      if (diff.inMinutes > 0) {
        return "Ends in ${diff.inMinutes}m";
      }

      return "Ending";
    } catch (_) {
      return "";
    }
  }
}