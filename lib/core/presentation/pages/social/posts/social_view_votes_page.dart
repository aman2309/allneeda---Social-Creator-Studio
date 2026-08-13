import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

/// Full-screen View votes page per Figma 787:47109.
/// Displays poll question, total votes, and options with counts and progress.
class SocialViewVotesPage extends StatelessWidget {
  const SocialViewVotesPage({
    super.key,
    required this.question,
    required this.options,
    required this.totalVotes,
    this.voteSummary,
    this.myVote,
  });

  final String question;
  final List<String> options;
  final int totalVotes;
  final Map<String, int>? voteSummary;
  final String? myVote;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: back + "View votes"
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 22.w,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'View votes',
                    style: AppTypography.bodyLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 18.sp,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 40.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Poll question
                    Text(
                      question.isEmpty ? 'Vote Results' : question,
                      style: AppTypography.bodyLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      totalVotes == 1
                          ? '1 person voted'
                          : '$totalVotes people voted',
                      style: AppTypography.bodySmall.copyWith(
                        color: Colors.white54,
                        fontSize: 13.sp,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    // Options as categories - Figma style
                    ...options.map((option) {
                      final summary = voteSummary;
                      final optionVotes = summary != null
                          ? (summary[option] ?? 0)
                          : 0;
                      final total = totalVotes > 0 ? totalVotes : 1;
                      final percent = (optionVotes / total) * 100;
                      final isMyVote = myVote == option;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 20.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  option,
                                  style: AppTypography.bodyMedium.copyWith(
                                    color: Colors.white,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(width: 8.w),
                                Icon(
                                  Icons.person_outline,
                                  size: 16.w,
                                  color: Colors.white54,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  '$optionVotes',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: Colors.white70,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: ThemedLinearProgress(
                                value: percent / 100,
                                minHeight: 8.h,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.1,
                                ),
                                color: isMyVote
                                    ? AppColors.dashboardPink
                                    : AppColors.dashboardPink.withValues(
                                        alpha: 0.5,
                                      ),
                              ),
                            ),
                            if (isMyVote) ...[
                              SizedBox(height: 6.h),
                              Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 14.sp,
                                    color: AppColors.dashboardPink,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'Your vote',
                                    style: AppTypography.bodySmall.copyWith(
                                      color: AppColors.dashboardPink,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
