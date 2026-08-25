import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';
import 'package:mr_amani_customer_app/features/support/presentation/pages/my_reports_page.dart';
import 'package:mr_amani_customer_app/features/support/presentation/widgets/report_submitted_widgets.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/user_block_provider.dart';
import 'package:provider/provider.dart';

/// Screen shown right after a report is submitted successfully.
///
/// Flow: Report BottomSheet → Submit → [ReportSubmittedPage]
/// → ("View your reports") → MyReportsPage.
class ReportSubmittedPage extends StatefulWidget {
  const ReportSubmittedPage({
    super.key,
    required this.realPostId,
    required this.username,
    required this.thumbnailUrl,
    this.creatorMongoId,
    this.statusLabel,
    this.reportId,
    this.reportedAt,
  });

  final int? realPostId;

  /// Reported post author's display name (dynamic, never hardcoded).
  final String username;

  /// Reported post thumbnail (dynamic).
  final String thumbnailUrl;

  /// Mongo id of the reported user — used by the existing block-user API.
  final String? creatorMongoId;

  /// Dynamic status from the create-report API response (e.g. "Under review").
  final String? statusLabel;

  /// Backend report id (Reel_Reports_id) from the create-report response.
  final int? reportId;

  /// When the report was created (from the create-report response).
  final DateTime? reportedAt;

  @override
  State<ReportSubmittedPage> createState() => _ReportSubmittedPageState();
}

class _ReportSubmittedPageState extends State<ReportSubmittedPage> {
  static const Color _successGreen = AppColors.promotionGreen;

  bool _hidePosts = true;
  bool _blockUser = true;
  bool _hideBusy = false;
  bool _blockBusy = false;

  @override
  void initState() {
    super.initState();
    _syncBlockState();
  }

  Future<void> _syncBlockState() async {
    final mongoId = widget.creatorMongoId;
    if (mongoId == null || mongoId.isEmpty) return;

    try {
      final blocked = await di.sl<UserBlockProvider>().isUserBlocked(mongoId);
      if (mounted && blocked != _blockUser) {
        setState(() => _blockUser = blocked);
      }
    } catch (_) {}
  }

  /// Closes the whole confirmation flow (this screen + the report screen).
  void _closeFlow() {
    Navigator.of(context)
      ..pop()
      ..pop();
  }

  Future<void> _onHidePostsChanged(bool value) async {
    setState(() => _hidePosts = value);

    final postId = widget.realPostId;
    if (postId == null) return;

    SocialReelProvider? provider;
    try {
      provider = context.read<SocialReelProvider>();
    } catch (_) {
      return;
    }

    if (value) {
      setState(() => _hideBusy = true);
      try {
        provider.toggleNotInterestedLocal(postId);
        await provider.markNotInterestedPost(realPostId: postId);
      } finally {
        if (mounted) setState(() => _hideBusy = false);
      }
    } else {
      provider.toggleNotInterestedLocal(postId);
    }
  }

  Future<void> _onBlockChanged(bool value) async {
    final mongoId = widget.creatorMongoId;
    if (mongoId == null || mongoId.isEmpty) return;

    setState(() {
      _blockUser = value;
      _blockBusy = true;
    });

    try {
      final provider = di.sl<UserBlockProvider>();
      final success = value
          ? await provider.blockUser(mongoId)
          : await provider.unblockUser(mongoId);

      if (!success && mounted) {
        setState(() => _blockUser = !value);
        AppSnackbar.showError(
          value ? 'Failed to block user' : 'Failed to unblock user',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _blockUser = !value);
        AppSnackbar.showError('Something went wrong');
      }
    } finally {
      if (mounted) setState(() => _blockBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 12.h),

              ReportCloseButton(onTap: _closeFlow),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 28.h),

                      SuccessCircle(color: _successGreen),

                      SizedBox(height: 24.h),

                      Text(
                        'Thanks for reporting.',
                        textAlign: TextAlign.center,
                        style: AppTypography.h2.copyWith(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),

                      SizedBox(height: 10.h),

                      Text(
                        'We will review your report and take action if there '
                        'is a violation of our community guidelines.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textMuted,
                          height: 1.5,
                        ),
                      ),

                      SizedBox(height: 32.h),

                      ReportActionCard(
                        leading: Icon(
                          Icons.flag_outlined,
                          size: 22.w,
                          color: Colors.white,
                        ),
                        content: Text(
                          'View your reports',
                          style: AppTypography.bodyMedium.copyWith(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          size: 24.w,
                          color: Colors.white,
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MyReportsPage(
                                realPostId: widget.realPostId,
                                username: widget.username,
                                thumbnailUrl: widget.thumbnailUrl,
                                reelProvider: context
                                    .read<SocialReelProvider>(),
                                initialStatusLabel: widget.statusLabel,
                                reportId: widget.reportId,
                              ),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: 14.h),

                      ReportActionCard(
                        leading: Icon(
                          Icons.visibility_off_outlined,
                          size: 22.w,
                          color: Colors.white,
                        ),
                        content: _buildDynamicLabel('Hide posts from'),
                        trailing: _buildSwitch(
                          value: _hidePosts,
                          busy: _hideBusy,
                          onChanged: _onHidePostsChanged,
                        ),
                      ),

                      SizedBox(height: 14.h),

                      ReportActionCard(
                        leading: Icon(
                          Icons.block,
                          size: 22.w,
                          color: Colors.white,
                        ),
                        content: _buildDynamicLabel('Block'),
                        trailing: _buildSwitch(
                          value: _blockUser,
                          busy: _blockBusy,
                          onChanged: _onBlockChanged,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.only(top: 16.h, bottom: 16.h),
                child: ReportDoneButton(onTap: _closeFlow),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDynamicLabel(String prefix) {
    return Text.rich(
      TextSpan(
        text: '$prefix ',
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 15.sp,
          fontWeight: FontWeight.w400,
          color: Colors.white,
        ),
        children: [
          TextSpan(
            text: '\u201C${widget.username}\u201D',
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildSwitch({
    required bool value,
    required bool busy,
    required ValueChanged<bool> onChanged,
  }) {
    if (busy) {
      return SizedBox(
        width: 22.w,
        height: 22.w,
        child: const CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return CupertinoSwitch(
      value: value,
      onChanged: onChanged,
      activeTrackColor: _successGreen,
      inactiveTrackColor: AppColors.reportSwitchInactive,
      thumbColor: Colors.white,
    );
  }
}

