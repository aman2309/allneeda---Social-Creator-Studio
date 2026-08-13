import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mr_amani_customer_app/core/presentation/pages/home/dashboard_page.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/local/reels/reules_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/local/reels/reward_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/widgets/submit_content_bottomsheet.dart';

class LocalChallengeOverlay extends StatelessWidget {
  const LocalChallengeOverlay({
    super.key,
    required this.data,
  });

  final DashboardFeedItemData data;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 15.w,
      right: 50.w,
      bottom: 105.h,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),

            SizedBox(height: 8.h),

            _buildInfoRow(context),

            SizedBox(height: 18.h),

            GestureDetector(
              onTap: () {
                _showSubmitContentBottomSheet(context);
              },

              child: Container(
                height: 45.h,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: .20),
                  ),
                ),
                child: Center(
                  child: Text(
                    "Submit your content",
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data.titleKey,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),

        SizedBox(height: 10.h),

        Text(
          data.captionKey,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: .92),
            fontSize: 14.sp,
            height: 1.35,
            fontWeight: FontWeight.w400,
          ),
        ),

        SizedBox(height: 12.h),

        Row(
          children: [
            Container(
              width: 6.w,
              height: 6.w,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),

            SizedBox(width: 10.w),

            Text(
              "Ends in ${data.duration ?? ""}",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 13.sp,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _glassChip(
            icon: Icons.card_giftcard_rounded,
            title: "Reward",
            onTap: () {
              _showRewardSheet(context);
            },
          ),
        ),

        SizedBox(width: 10.w),

        Expanded(
          child: _glassChip(
            icon: Icons.menu_book_outlined,
            title: "Rules",
            onTap: () {
              _showRulesSheet(context);
            },
          ),
        ),

        SizedBox(width: 10.w),

        Expanded(
          child: _glassChip(
            title:
            "${data.currentParticipants ?? 0}/${data.maxParticipants ?? 0}",
          ),
        ),
      ],
    );
  }

  Widget _glassChip({
    IconData? icon,
    required String title,
    VoidCallback? onTap,
  }) {
    final child = ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 18,
          sigmaY: 18,
        ),
        child: Container(
          height: 40.h,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: .20),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  color: Colors.white,
                  size: 18.sp,
                ),
                SizedBox(width: 5.w),
              ],
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 13.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (onTap == null) {
      return child;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(30.r),
      onTap: onTap,
      child: child,
    );
  }

  void _showRewardSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return RewardBottomSheet(
          title: data.reward ?? "No Reward",
          description: data.usage,
        );
      },
    );
  }
  void _showRulesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return RulesBottomSheet(
          rules: data.rules ?? "No rules available.",
        );
      },
    );
  }

  void _showSubmitContentBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return SubmitContentBottomSheet(
          challengeId: data.realPostId ??0,
        );
      },
    );
  }
}


