import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/download/live_recording_download_service.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_summary_data.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/share/live_share_bottom_sheet.dart';
import 'package:provider/provider.dart';

class LiveSummaryPage extends StatefulWidget {
  final LiveSessionSummaryData data;

  const LiveSummaryPage({super.key, required this.data});

  @override
  State<LiveSummaryPage> createState() => _LiveSummaryPageState();
}

class _LiveSummaryPageState extends State<LiveSummaryPage> {
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Fetch latest summary from server on entry
      context.read<SocialMediaLiveProvider>().getSocialMediaLiveSummary(
        widget.data.liveId.isNotEmpty
            ? widget.data.liveId
            : widget.data.socialMediaLiveId,
      );
    });
  }

  Future<void> _handleDownload() async {
    final provider = context.read<SocialMediaLiveProvider>();
    final summary = provider.liveSummary ?? widget.data;
    final liveId = summary.liveId.isNotEmpty
        ? summary.liveId
        : widget.data.liveId;
    final downloadUrl = await provider.fetchLiveDownloadUrl(liveId);

    if (!mounted) return;

    if (downloadUrl == null || downloadUrl.isEmpty) {
      AppSnackbar.showError(
        'Live recording is not available yet. Please try again in a moment.',
      );
      return;
    }

    await LiveRecordingDownloadService.download(
      context: context,
      remoteUrl: downloadUrl,
      liveId: liveId,
      viewCount: summary.totalViews,
      durationSeconds: _durationToSeconds(summary.duration),
    );
  }

  int? _durationToSeconds(String raw) {
    final parts = raw.split(':');
    if (parts.length != 3) return null;
    final hours = int.tryParse(parts[0]) ?? 0;
    final minutes = int.tryParse(parts[1]) ?? 0;
    final seconds = int.tryParse(parts[2]) ?? 0;
    return hours * 3600 + minutes * 60 + seconds;
  }

  Future<void> _handleShare() async {
    final provider = context.read<SocialMediaLiveProvider>();
    final liveId = provider.liveSummary?.liveId ?? widget.data.liveId;
    if (liveId.isEmpty) {
      return;
    }

    setState(() => _isProcessing = true);
    final shareData = await provider.shareSocialMediaLive(liveId);
    setState(() => _isProcessing = false);

    if (!mounted) return;

    if (shareData != null) {
      LiveShareBottomSheet.show(
        context,
        shareText: shareData.shareMessage,
        liveId: liveId,
        title: shareData.shareTitle,
      );
    }
  }

  Future<void> _handleDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          'Delete Recording?',
          style: GoogleFonts.sora(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this live recording?',
          style: GoogleFonts.sora(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.sora(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete',
              style: GoogleFonts.sora(
                color: Colors.redAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!mounted) return;
      setState(() => _isProcessing = true);
      final provider = context.read<SocialMediaLiveProvider>();
      final liveId = provider.liveSummary?.liveId ?? widget.data.liveId;
      final success = await provider.discardRecording(liveId: liveId);
      setState(() => _isProcessing = false);

      if (mounted) {
        if (success) {
          context.pop();
        }
      }
    }
  }

  Future<void> _handleSave() async {
    final provider = context.read<SocialMediaLiveProvider>();
    final liveId = provider.liveSummary?.liveId ?? widget.data.liveId;
    if (liveId.isEmpty) return;

    setState(() => _isProcessing = true);
    await provider.saveSocialMediaLive(liveId);
    if (mounted) setState(() => _isProcessing = false);
  }

  Future<void> _handleToggleHighlight() async {
    final provider = context.read<SocialMediaLiveProvider>();
    final liveId = provider.liveSummary?.liveId ?? widget.data.liveId;
    if (liveId.isEmpty) return;

    setState(() => _isProcessing = true);
    await provider.toggleHighlightLive(liveId);
    if (mounted) setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: 30.h),
                          // Success Icon
                          Image.asset(
                            'assets/images/social/ic_green_tick.png',
                            width: 100.w,
                            height: 100.w,
                          ),
                          SizedBox(height: 25.h),
                          Text(
                            'LIVE ended',
                            style: GoogleFonts.sora(
                              color: Colors.white,
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Thanks for going LIVE!',
                            style: GoogleFonts.sora(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          SizedBox(height: 30.h),

                          // Live Summary Section (Matching reference image)
                          Consumer<SocialMediaLiveProvider>(
                            builder: (context, provider, _) {
                              final summary =
                                  provider.liveSummary ?? widget.data;
                              return Container(
                                padding: EdgeInsets.all(20.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0D0D0D),
                                  borderRadius: BorderRadius.circular(32.r),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Live summery',
                                          style: GoogleFonts.sora(
                                            color: Colors.white,
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (provider.isSummaryLoading) ...[
                                          SizedBox(width: 12.w),
                                          SizedBox(
                                            width: 14.w,
                                            height: 14.w,
                                            child:
                                                const CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.white70,
                                                ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    SizedBox(height: 15.h),
                                    GridView.count(
                                      shrinkWrap: true,
                                      padding: EdgeInsets.zero,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 12.h,
                                      crossAxisSpacing: 12.w,
                                      childAspectRatio: 1.1,
                                      children: [
                                        _buildSummaryItem(
                                          icon: Image.asset(
                                            'assets/icons/live/ic_eye.webp',
                                            width: 24.w,
                                            height: 24.w,
                                            color: Colors.white,
                                          ),
                                          label: 'Total views',
                                          value: _formatCount(
                                            summary.totalViews,
                                          ),
                                        ),
                                        _buildSummaryItem(
                                          icon: Image.asset(
                                            'assets/icons/social/home_feed/ic_heart.webp',
                                            width: 24.w,
                                            height: 24.w,
                                            color: Colors.white,
                                          ),
                                          label: 'Likes',
                                          value: _formatCount(summary.likes),
                                        ),
                                        _buildSummaryItem(
                                          icon: Image.asset(
                                            'assets/icons/social/home_feed/ic_comment.webp',
                                            width: 24.w,
                                            height: 24.w,
                                            color: Colors.white,
                                          ),
                                          label: 'Comments',
                                          value: _formatCount(summary.comments),
                                        ),
                                        _buildSummaryItem(
                                          icon: Image.asset(
                                            'assets/icons/social/home_feed/ic_share.webp',
                                            width: 24.w,
                                            height: 24.w,
                                            color: Colors.white,
                                          ),
                                          label: 'Shares',
                                          value: _formatCount(summary.shares),
                                        ),
                                        _buildSummaryItem(
                                          icon: Icon(
                                            Icons.person_add_alt_1_rounded,
                                            color: Colors.white,
                                            size: 24.w,
                                          ),
                                          label: 'New followers',
                                          value: _formatCount(
                                            summary.newFollowers,
                                          ),
                                        ),
                                        _buildSummaryItem(
                                          icon: Icon(
                                            Icons.groups_rounded,
                                            color: Colors.white,
                                            size: 24.w,
                                          ),
                                          label: 'Peak viewers',
                                          value: _formatCount(
                                            summary.peakViewers,
                                          ),
                                        ),
                                        _buildSummaryItem(
                                          icon: Icon(
                                            Icons.card_giftcard_rounded,
                                            color: Colors.white,
                                            size: 24.w,
                                          ),
                                          label: 'Gifts earned',
                                          value:
                                              '\$${_formatCount(summary.giftsEarned)}',
                                        ),
                                        _buildSummaryItem(
                                          icon: Icon(
                                            Icons.access_time_rounded,
                                            color: Colors.white,
                                            size: 24.w,
                                          ),
                                          label: 'Live duration',
                                          value: _formatDuration(
                                            summary.duration,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),

                          SizedBox(height: 30.h),

                          // Next Actions Section
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'What would you like to do next ?',
                              style: GoogleFonts.sora(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          SizedBox(height: 20.h),

                          Consumer<SocialMediaLiveProvider>(
                            builder: (context, provider, _) {
                              final summary =
                                  provider.liveSummary ?? widget.data;
                              return GridView.count(
                                shrinkWrap: true,
                                padding: EdgeInsets.only(bottom: 20.h),
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisCount: 3,
                                mainAxisSpacing: 10.h,
                                crossAxisSpacing: 10.w,
                                childAspectRatio: 1.1,
                                children: [
                                  _buildActionItem(
                                    icon: Icon(
                                      summary.isSaved
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                      size: 26.w,
                                    ),
                                    label: summary.isSaved ? 'Unsave' : 'Save',
                                    onTap: _handleSave,
                                  ),
                                  if (provider.autoDownloadEnabled)
                                    _buildActionItem(
                                      icon: Icon(
                                        Icons.download_for_offline_outlined,
                                        color: Colors.white.withValues(
                                          alpha: 0.9,
                                        ),
                                        size: 26.w,
                                      ),
                                      label: 'Download',
                                      onTap: _handleDownload,
                                    ),
                                  _buildActionItem(
                                    icon: Image.asset(
                                      'assets/icons/social/home_feed/ic_share.webp',
                                      width: 26.w,
                                      height: 26.w,
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                    ),
                                    label: 'Share',
                                    onTap: _handleShare,
                                  ),
                                  _buildActionItem(
                                    icon: Icon(
                                      summary.isHighlighted
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                      color: summary.isHighlighted
                                          ? Colors.amber
                                          : Colors.white.withValues(alpha: 0.9),
                                      size: 26.w,
                                    ),
                                    label: 'Highlights',
                                    onTap: _handleToggleHighlight,
                                  ),
                                  _buildActionItem(
                                    icon: Image.asset(
                                      'assets/icons/social/chat_delete.webp',
                                      width: 26.w,
                                      height: 26.w,
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                    ),
                                    label: 'Delete',
                                    color: const Color(0xFFE94057),
                                    onTap: _handleDelete,
                                  ),
                                ],
                              );
                            },
                          ),
                          SizedBox(height: 100.h), // Space for fixed button
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Fixed Done Button at bottom
          Positioned(
            left: 20.w,
            right: 20.w,
            bottom: 24.h,
            child: SizedBox(
              width: double.infinity,
              height: 58.h,
              child: ElevatedButton(
                onPressed: () => context.pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE94057),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18.r),
                  ),
                ),
                child: Text(
                  'Done',
                  style: GoogleFonts.sora(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),

          if (_isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.7),
              child: const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFE94057),
                  strokeWidth: 3,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required Widget icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon,
          SizedBox(height: 12.h),
          Text(
            label,
            style: GoogleFonts.sora(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: GoogleFonts.sora(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem({
    required Widget icon,
    required String label,
    Color color = Colors.white,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF141414),
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.05),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            SizedBox(height: 10.h),
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.sora(
                color: color.withValues(alpha: 0.8),
                fontSize: 12.sp,
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  String _formatDuration(String raw) {
    final parts = raw.split(':');
    if (parts.length != 3) return raw;
    final hours = int.tryParse(parts[0]) ?? 0;
    final minutes = int.tryParse(parts[1]) ?? 0;
    final seconds = int.tryParse(parts[2]) ?? 0;

    if (hours > 0) return '${hours}hr ${minutes}min';
    if (minutes > 0) return '${minutes}min';
    return '${seconds}s';
  }
}
