import 'package:flutter/cupertino.dart';
// import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/social_reel_provider.dart';

// import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/user_block_provider.dart';

import '../../../../export.dart';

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

  bool _hidePosts = false;
  bool _blockUser = false;
  final bool _hideBusy = false;
  final bool _blockBusy = false;

  void _closeFlow() {
    Navigator.of(context)
      ..pop()
      ..pop();
  }

  Future<void> _onHidePostsChanged(bool value) async {
    final mongoId = widget.creatorMongoId;
    print(
      '[ReportSubmittedPage] _onHidePostsChanged: value=$value, mongoId=$mongoId',
    );

    // TODO: Re-enable API call once creatorMongoId logic is fixed
    /*
    if (mongoId == null || mongoId.isEmpty) {
      AppSnackbar.showError('User ID missing. Cannot perform action.');
      return;
    }
    */

    setState(() {
      _hidePosts = value;
      // _hideBusy = true; // No need for busy indicator if no API call
    });

    /*
    try {
      final provider = di.sl<UserBlockProvider>();
      final success = value
          ? await provider.hideUser(mongoId!)
          : await provider.unhideUser(mongoId!);

      if (!success && mounted) {
        setState(() => _hidePosts = !value);
        AppSnackbar.showError(
          value ? 'Failed to hide posts' : 'Failed to unhide posts',
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _hidePosts = !value);
        AppSnackbar.showError('Something went wrong');
      }
    } finally {
      if (mounted) setState(() => _hideBusy = false);
    }
    */
  }

  Future<void> _onBlockChanged(bool value) async {
    final mongoId = widget.creatorMongoId;
    print(
      '[ReportSubmittedPage] _onBlockChanged: value=$value, mongoId=$mongoId',
    );

    // TODO: Re-enable API call once creatorMongoId logic is fixed
    /*
    if (mongoId == null || mongoId.isEmpty) {
      AppSnackbar.showError('User ID missing. Cannot perform action.');
      return;
    }
    */

    setState(() {
      _blockUser = value;
      // _blockBusy = true; // No need for busy indicator if no API call
    });

    /*
    try {
      final provider = di.sl<UserBlockProvider>();
      final success = value
          ? await provider.blockUser(mongoId!)
          : await provider.unblockUser(mongoId!);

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
    */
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

                      AppText(
                        'Thanks for reporting.',
                        textAlign: TextAlign.center,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),

                      SizedBox(height: 10.h),

                      AppText(
                        'We will review your report and take action if there '
                        'is a violation of our community guidelines.',
                        textAlign: TextAlign.center,
                        fontSize: 15,
                        fontWeight: FontWeight.w300,
                        color: AppColors.textMuted,
                        height: 1.5,
                      ),

                      SizedBox(height: 32.h),

                      ReportActionCard(
                        leading: SvgPicture.asset(AppAssets.reportFlag),
                        content: AppText(
                          'View your reports',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 20.w,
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
                        leading: SvgPicture.asset(AppAssets.reportHide),
                        content: _buildDynamicLabel('Hide posts from'),
                        onTap: _hideBusy
                            ? null
                            : () => _onHidePostsChanged(!_hidePosts),
                        trailing: AbsorbPointer(
                          child: _buildSwitch(
                            value: _hidePosts,
                            busy: _hideBusy,
                            onChanged: _onHidePostsChanged,
                          ),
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
                        onTap: _blockBusy
                            ? null
                            : () => _onBlockChanged(!_blockUser),
                        trailing: AbsorbPointer(
                          child: _buildSwitch(
                            value: _blockUser,
                            busy: _blockBusy,
                            onChanged: _onBlockChanged,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.only(top: 16.h, bottom: 16.h),
                child: CustomGradientButton(
                  label: 'Done',
                  onPressed: _closeFlow,
                ),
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
        style: GoogleFonts.sora(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        children: [
          TextSpan(
            text: '\u201C${widget.username}\u201D',
            style: GoogleFonts.sora(
              fontSize: 15,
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
        child: const CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white,
        ),
      );
    }

    return CupertinoSwitch(
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFF35C759),
      trackColor: const Color(0xFF3A3A3A),
    );
  }
}
