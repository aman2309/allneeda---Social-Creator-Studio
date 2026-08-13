import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:mr_amani_customer_app/core/presentation/pages/home/dashboard_page.dart';

class OpinionOverlay extends StatelessWidget {
  const OpinionOverlay({
    super.key,
    required this.reel,
    required this.onReplyTap,
  });

  final DashboardFeedItemData reel;

  final VoidCallback onReplyTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [

        /// Caption
        Text(
          reel.captionKey.isEmpty
              ? "Opinion Challenge"
              : reel.captionKey,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),

        SizedBox(height: 8.h),

        /// Duration
        if ((reel.expiresAt ?? "").isNotEmpty)
          Row(
            children: [

              const Icon(
                Icons.circle,
                color: Colors.white70,
                size: 5,
              ),

              SizedBox(width: 8.w),

              Text(
                _timeLeft(reel.expiresAt!),
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

        SizedBox(height: 24.h),

        /// Reply Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onReplyTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: .12),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.r),
              ),
            ),
            child: Text(
              "Reply",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _timeLeft(String expiry) {
    try {
      final end = DateTime.parse(expiry).toLocal();

      final diff = end.difference(DateTime.now());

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