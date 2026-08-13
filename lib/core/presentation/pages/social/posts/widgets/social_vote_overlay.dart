import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';

class SocialVoteOverlay extends StatefulWidget {
  const SocialVoteOverlay({
    super.key,
    required this.realPostId,
    required this.question,
    required this.options,
    this.voteCount = 0,
    this.votedByMe = false,
    this.voteExpiry,
    this.myVote,
    this.voteSummary,
  });

  final int realPostId;
  final String question;
  final List<String> options;
  final int voteCount;
  final bool votedByMe;

  /// Raw vote expiry string from API, e.g. "2026-01-25T10:00:00Z"
  final String? voteExpiry;

  /// The option text that the current user voted for, e.g. "Yes".
  final String? myVote;

  /// Summary of votes per option, including "total" key.
  /// Example: { "total": 7, "Yes": 2, "No": 5 }.
  final Map<String, int>? voteSummary;

  @override
  State<SocialVoteOverlay> createState() => _SocialVoteOverlayState();
}

class _SocialVoteOverlayState extends State<SocialVoteOverlay> {
  String? _selectedOption;
  bool _isVoting = false;

  Future<void> _handleVote(String option) async {
    // Compute expiry from vote_expiry string
    bool isExpired = false;
    if (widget.voteExpiry != null && widget.voteExpiry!.isNotEmpty) {
      final expiry = DateTime.tryParse(widget.voteExpiry!);
      if (expiry != null && DateTime.now().isAfter(expiry)) {
        isExpired = true;
      }
    }

    if (_isVoting || widget.votedByMe || isExpired) return;

    setState(() {
      _selectedOption = option;
      _isVoting = true;
    });

    final provider = context.read<SocialReelProvider>();
    await provider.voteOnReel(realPostId: widget.realPostId, option: option);

    if (mounted) {
      setState(() {
        _isVoting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Compute expiry from vote_expiry string
    bool isExpired = false;
    Duration? remaining;
    if (widget.voteExpiry != null && widget.voteExpiry!.isNotEmpty) {
      final expiry = DateTime.tryParse(widget.voteExpiry!);
      if (expiry != null) {
        final now = DateTime.now().toUtc();
        if (now.isAfter(expiry)) {
          isExpired = true;
        } else {
          remaining = expiry.difference(now);
        }
      }
    }

    // If vote has expired, show compact summary - tappable to open View votes screen
    if (isExpired) {
      return GestureDetector(
        onTap: () => _navigateToViewVotesScreen(context),
        child: IntrinsicWidth(
          child: Container(
            constraints: BoxConstraints(minWidth: 150.w, maxWidth: 240.w),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.dashboardPink, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.question.isEmpty ? 'Question' : widget.question,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 6.h),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.voteCount > 0
                          ? 'Voting ended · ${widget.voteCount} votes'
                          : 'Voting ended',
                      style: AppTypography.bodySmall.copyWith(
                        color: Colors.white54,
                        fontSize: 10.sp,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(width: 6.w),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 10.sp,
                      color: Colors.white54,
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  'Tap to view votes',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.dashboardPink,
                    fontSize: 9.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Figma post view: question, "Select one to begin", options with radio + progress + count, "View votes" button
    return IntrinsicWidth(
      child: Container(
        constraints: BoxConstraints(minWidth: 180.w, maxWidth: 260.w),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: AppColors.dashboardPink.withValues(alpha: 0.6),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.question.isEmpty ? 'Question' : widget.question,
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15.sp,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (remaining != null) ...[
              SizedBox(height: 4.h),
              Text(
                _formatRemaining(remaining),
                style: AppTypography.bodySmall.copyWith(
                  color: Colors.white54,
                  fontSize: 11.sp,
                ),
              ),
            ],
            if (!widget.votedByMe && _selectedOption == null)
              Padding(
                padding: EdgeInsets.only(top: 6.h),
                child: Text(
                  'Select one to begin',
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white70,
                    fontSize: 12.sp,
                  ),
                ),
              ),
            SizedBox(height: 12.h),
            ...widget.options.map((option) {
              final isSelected =
                  _selectedOption == option || widget.myVote == option;
              final summary = widget.voteSummary;
              final optionVotes = summary != null ? (summary[option] ?? 0) : 0;
              final totalVotes = summary != null
                  ? (summary['total'] ?? widget.voteCount)
                  : widget.voteCount;
              final double percent = (totalVotes > 0 && optionVotes > 0)
                  ? (optionVotes / totalVotes)
                  : 0.0;
              return Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: InkWell(
                  onTap: widget.votedByMe ? null : () => _handleVote(option),
                  borderRadius: BorderRadius.circular(10.r),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Radio button (empty circle or filled when selected)
                      Container(
                        width: 20.w,
                        height: 20.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.dashboardPink
                                : Colors.white54,
                            width: 1.5,
                          ),
                          color: isSelected
                              ? AppColors.dashboardPink.withValues(alpha: 0.3)
                              : Colors.transparent,
                        ),
                        child: isSelected
                            ? Center(
                                child: Container(
                                  width: 8.w,
                                  height: 8.w,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.dashboardPink,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    option,
                                    style: AppTypography.bodySmall.copyWith(
                                      color: Colors.white,
                                      fontSize: 13.sp,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (widget.myVote == option) ...[
                                  SizedBox(width: 6.w),
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 14.sp,
                                    color: AppColors.dashboardPink,
                                  ),
                                ],
                              ],
                            ),
                            SizedBox(height: 6.h),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: ThemedLinearProgress(
                                value: percent,
                                minHeight: 4.h,
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.1,
                                ),
                                color: AppColors.dashboardPink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        '$optionVotes',
                        style: AppTypography.bodySmall.copyWith(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (isSelected && _isVoting) ...[
                        SizedBox(width: 6.w),
                        SizedBox(
                          width: 14.w,
                          height: 14.w,
                          child: const ThemedLoader(
                            useLightColor: true,
                            strokeWidth: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
            SizedBox(height: 10.h),
            // View votes - tappable text (not button) per Figma
            GestureDetector(
              onTap: () => _navigateToViewVotesScreen(context),
              child: Text(
                'View votes',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.dashboardPink,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToViewVotesScreen(BuildContext context) {
    final totalVotes = widget.voteSummary?['total'] ?? widget.voteCount;
    context.push(
      AppRoutes.socialViewVotes,
      extra: <String, dynamic>{
        'question': widget.question,
        'options': widget.options,
        'totalVotes': totalVotes,
        'voteSummary': widget.voteSummary,
        'myVote': widget.myVote,
      },
    );
  }

  /// Format remaining time until expiry as a short "expires in" string.
  /// Examples: "Expires in 5m", "Expires in 2h", "Expires in 3d".
  String _formatRemaining(Duration remaining) {
    final totalMinutes = remaining.inMinutes;
    if (totalMinutes <= 0) {
      return 'Expires soon';
    }
    if (totalMinutes < 60) {
      return 'Expires in ${totalMinutes}m';
    }
    final totalHours = remaining.inHours;
    if (totalHours < 24) {
      return 'Expires in ${totalHours}h';
    }
    final totalDays = remaining.inDays;
    return 'Expires in ${totalDays}d';
  }
}
