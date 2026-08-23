import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/providers/social_create_provider.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/live_goal_provider.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/live_gift_selection_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/pages/live_select_followers_page.dart';

class LiveSettingsBottomSheet {
  const LiveSettingsBottomSheet({
    required this.shareText,
    this.liveId,
    this.title,
  });

  final String shareText;
  final String? liveId;
  final String? title;

  /// Shows the Live Settings bottom sheet. Returns when dismissed.
  static Future<void> show(
    BuildContext context, {
    SocialCreateProvider? provider,
    SocialMediaLiveProvider? liveProvider,
    required String liveId,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LiveSettingsContent(
        provider: provider,
        liveProvider: liveProvider,
        liveId: liveId,
      ),
    );
  }
}

class _LiveSettingsContent extends StatefulWidget {
  const _LiveSettingsContent({
    this.provider,
    this.liveProvider,
    required this.liveId,
  });

  final SocialCreateProvider? provider;
  final SocialMediaLiveProvider? liveProvider;
  final String liveId;

  @override
  State<_LiveSettingsContent> createState() => _LiveSettingsContentState();
}

class _LiveSettingsContentState extends State<_LiveSettingsContent> {
  Future<void> _updateLiveSettings() async {
    final provider =
        widget.provider ??
        Provider.of<SocialCreateProvider>(context, listen: false);

    if (widget.liveId.isEmpty) {
      debugPrint("❌ Live Id is empty");
      return;
    }

    await provider.updateLiveSettings(context: context, liveId: widget.liveId);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      builder: (context, controller) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: ListView(
            controller:
                controller, // <-- key fix: attach the sheet's controller
            padding: EdgeInsets.zero,
            children: [
              // handle
              Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Center(
                  child: Container(
                    width: 80.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Row(
                  children: [
                    Text(
                      'More',
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 20.sp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Divider(color: Colors.white12, height: 1),
              SizedBox(height: 14.h),

              /// LIVE GIFTS
              Container(
                margin: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1D),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.card_giftcard_outlined,
                        color: Colors.white,
                        size: 24.sp,
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Live gifts',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              'Allow users to send gifts during your LIVE.',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFF9D9D9D),
                                fontSize: 14.sp,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value:
                            (widget.provider ??
                                    Provider.of<SocialCreateProvider>(
                                      context,
                                      listen: true,
                                    ))
                                .liveGiftsEnabled,
                        onChanged: (value) async {
                          final provider =
                              widget.provider ??
                              Provider.of<SocialCreateProvider>(
                                context,
                                listen: false,
                              );

                          debugPrint("");
                          debugPrint("========== LIVE GIFTS ==========");
                          debugPrint(
                            "Old Value : ${provider.liveGiftsEnabled}",
                          );
                          debugPrint("New Value : $value");

                          provider.setLiveGiftsEnabled(value);

                          setState(() {});

                          await _updateLiveSettings();

                          debugPrint(
                            "========== LIVE GIFTS UPDATED ==========",
                          );
                        },
                        activeThumbColor: Colors.white,
                        activeTrackColor: const Color(0xFF34C759),
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: const Color(0xFF3A3A3A),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 14.h),

              /// GIFTS SETTING
              _menuCard(
                icon: Icons.volunteer_activism_outlined,
                title: 'Gifts setting',
                subtitle: 'Recommended gifts',
                onTap: () => _showGiftsSettingBottomSheet(context),
              ),

              SizedBox(height: 14.h),

              /// ABOUT ME
              Container(
                margin: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1D),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16.r),
                  onTap: () => _showAboutMeBottomSheet(context),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.account_circle_outlined,
                          color: Colors.white,
                          size: 26.sp,
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'About me',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Text(
                                'Introduce yourself and your LIVE.',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF9D9D9D),
                                  fontSize: 14.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: 14.h),

              /// MANAGE CROSS LIVE STREAM
              _menuCard(
                icon: Icons.sync_outlined,
                title: 'Manage cross LIVE stream',
                subtitle: 'Manage platforms for cross live streaming.',
                onTap: () => _showManageCrossLiveStreamBottomSheet(context),
              ),

              SizedBox(height: 14.h),

              /// ANNOUNCEMENT
              Container(
                margin: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1D),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16.r),
                  onTap: () => _showAnnouncementBottomSheet(context),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.campaign_outlined,
                          color: Colors.white,
                          size: 26.sp,
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Announcement',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 1.h),
                              Text(
                                'Pin a message for all viewers to see.',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF9D9D9D),
                                  fontSize: 14.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: 14.h),

              /// RANKING
              Container(
                margin: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1D),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16.r),
                  onTap: () => _showRankingBottomSheet(context),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.emoji_events_outlined,
                          color: Colors.white,
                          size: 24.sp,
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Text(
                            'Ranking',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: 14.h),

              /// COMMENT SETTINGS
              Container(
                margin: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1D),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16.r),
                  onTap: () => _showCommentSettingsBottomSheet(context),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          color: Colors.white,
                          size: 24.sp,
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Text(
                            'Comment settings',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: 14.h),

              /// PRIVACY OPTIONS
              _menuCard(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy options',
                onTap: () => _showPrivacyOptionsBottomSheet(context),
              ),

              SizedBox(height: 14.h),

              /// REMOVE BACKGROUND NOISE
              _menuCard(
                icon: Icons.graphic_eq,
                title: 'Remove background noise',
                subtitle: 'Allow viewers to listen your voice more clearly.',
                trailing: Switch(
                  value:
                      (widget.liveProvider ??
                              Provider.of<SocialMediaLiveProvider>(
                                context,
                                listen: true,
                              ))
                          .noiseSuppressionEnabled,
                  onChanged: (value) {
                    final liveProvider =
                        widget.liveProvider ??
                        Provider.of<SocialMediaLiveProvider>(
                          context,
                          listen: false,
                        );
                    liveProvider.setNoiseSuppression(value);
                  },
                  activeThumbColor: Colors.white,
                  activeTrackColor: const Color(0xFF34C759),
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: const Color(0xFF3A3A3A),
                ),
              ),

              SizedBox(height: 14.h),

              /// DOWNLOAD LIVE
              _menuCard(
                icon: Icons.download_outlined,
                title: 'Download LIVE',
                subtitle:
                    'If the button is turn on your LIVE will be downloaded in your phone storage.',
                trailing: Switch(
                  value:
                      (widget.liveProvider ??
                              Provider.of<SocialMediaLiveProvider>(
                                context,
                                listen: true,
                              ))
                          .autoDownloadEnabled,
                  onChanged: (value) {
                    final liveProvider =
                        widget.liveProvider ??
                        Provider.of<SocialMediaLiveProvider>(
                          context,
                          listen: false,
                        );
                    liveProvider.setAutoDownloadEnabled(value);
                  },
                  activeThumbColor: Colors.white,
                  activeTrackColor: const Color(0xFF34C759),
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: const Color(0xFF3A3A3A),
                ),
              ),

              SizedBox(
                height: 24.h,
              ), // bottom breathing room, avoids clipped last item
            ],
          ),
        );
      },
    );
  }

  /// Shared row layout for the new More-sheet entries: icon + title(+
  /// subtitle) + either a chevron (tap opens a sub-sheet) or a trailing
  /// widget (e.g. an inline Switch) supplied by the caller.
  Widget _menuCard({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1D),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 26.sp),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 1.h),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF9D9D9D),
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              trailing ?? Icon(Icons.arrow_forward_ios, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  void _showGiftsSettingBottomSheet(BuildContext context) {
    // Reuses the exact gift-picker sheet already shipped for the Live Goal
    // flow (see live_goal_bottom_sheet.dart's "Add gift" button) rather than
    // building a second gift catalog UI.
    showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return ChangeNotifierProvider<LiveGoalProvider>(
          create: (_) => sl<LiveGoalProvider>()..loadGifts(),
          child: const LiveGiftSelectionBottomSheet(),
        );
      },
    );
  }

  void _showManageCrossLiveStreamBottomSheet(BuildContext context) {
    final provider =
        widget.provider ??
        Provider.of<SocialCreateProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.55,
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              ),
              child: Column(
                children: [
                  SizedBox(height: 12.h),
                  Container(
                    width: 60.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Row(
                      children: [
                        Text(
                          "Manage platforms",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                          ),
                        ),
                        Spacer(),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 20.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18.h),
                  Divider(color: Colors.white10, height: 1),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 16.h,
                      ),
                      children: [
                        _platformRow(
                          assetPath:
                              'assets/images/allneeda_logo_transparent.webp',
                          label: 'Alneeda',
                          value: true,
                          // The live is always broadcasting on Alneeda itself —
                          // this destination can't be turned off mid-session.
                          onChanged: null,
                        ),
                        SizedBox(height: 16.h),
                        _platformRow(
                          assetPath: 'assets/images/share/facebook.webp',
                          label: 'Facebook',
                          value: provider.crossPostFacebook,
                          onChanged: (v) {
                            provider.setCrossPostFacebook(v);
                            setModalState(() {});
                          },
                        ),
                        SizedBox(height: 16.h),
                        _platformRow(
                          assetPath: 'assets/images/share/instagram.webp',
                          label: 'Instagram',
                          value: provider.crossPostInstagram,
                          onChanged: (v) {
                            provider.setCrossPostInstagram(v);
                            setModalState(() {});
                          },
                        ),
                        SizedBox(height: 16.h),
                        _platformRow(
                          assetPath: 'assets/images/share/tiktok.webp',
                          label: 'Tiktok',
                          value: provider.crossPostTiktok,
                          onChanged: (v) {
                            provider.setCrossPostTiktok(v);
                            setModalState(() {});
                          },
                        ),
                        SizedBox(height: 16.h),
                        _platformRow(
                          assetPath: 'assets/images/share/x.webp',
                          label: 'Twitter',
                          value: provider.crossPostTwitter,
                          onChanged: (v) {
                            provider.setCrossPostTwitter(v);
                            setModalState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _platformRow({
    required String assetPath,
    required String label,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: Image.asset(
            assetPath,
            width: 36.w,
            height: 36.w,
            fit: BoxFit.cover,
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: const Color(0xFF34C759),
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: const Color(0xFF3A3A3A),
        ),
      ],
    );
  }

  void _showPrivacyOptionsBottomSheet(BuildContext context) {
    final provider =
        widget.provider ??
        Provider.of<SocialCreateProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isPrivate =
                provider.livePrivacy == LivePrivacyOption.private_;

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.75,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 12.h),
                  Container(
                    width: 60.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Icon(
                            Icons.arrow_back_outlined,
                            color: Colors.white,
                            size: 22.sp,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          "Privacy options",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 18.h),
                  Divider(color: Colors.white10, height: 1),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 24.h),
                      child: Column(
                        children: [
                          _privacyOptionRow(
                            icon: Icons.public,
                            option: LivePrivacyOption.everyone,
                            current: provider.livePrivacy,
                            onSelected: (value) async {
                              provider.setLivePrivacy(value);
                              setModalState(() {});
                              await _updateLiveSettings();
                            },
                          ),
                          SizedBox(height: 14.h),
                          _privacyOptionRow(
                            icon: Icons.people_outline,
                            option: LivePrivacyOption.followers,
                            current: provider.livePrivacy,
                            onSelected: (value) async {
                              provider.setLivePrivacy(value);
                              setModalState(() {});
                              await _updateLiveSettings();
                            },
                          ),
                          SizedBox(height: 14.h),
                          _privacyOptionRow(
                            icon: Icons.lock_outline_rounded,
                            option: LivePrivacyOption.private_,
                            current: provider.livePrivacy,
                            onSelected: (value) async {
                              provider.setLivePrivacy(value);
                              setModalState(() {});
                              await _updateLiveSettings();
                            },
                          ),
                          if (isPrivate) ...[
                            SizedBox(height: 16.h),
                            _selectFollowersCard(
                              context,
                              provider,
                              setModalState,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _selectFollowersCard(
    BuildContext context,
    SocialCreateProvider provider,
    void Function(void Function()) setModalState,
  ) {
    final count = provider.privateLiveViewerIds.length;

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.of(context).push<Set<String>>(
          MaterialPageRoute(
            builder: (_) => LiveSelectFollowersPage(
              initiallySelected: provider.privateLiveViewerIds,
            ),
          ),
        );
        if (result != null) {
          provider.setPrivateLiveViewerIds(result);
          setModalState(() {});
        }
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: const Color(0xFFF9246B),
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select followers',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      '$count selected',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward, color: Colors.white, size: 22.sp),
          ],
        ),
      ),
    );
  }

  Widget _privacyOptionRow({
    required IconData icon,
    required LivePrivacyOption option,
    required LivePrivacyOption current,
    required ValueChanged<LivePrivacyOption> onSelected,
  }) {
    final isSelected = option == current;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onSelected(option),
      child: Container(
        // Only the selected row nests another container to fake a gradient
        // border, so its padding here is the border's thickness — kept
        // small on purpose. The unselected look (dark fill + thin solid
        // border) doesn't need that trick, so it keeps its full padding as
        // the row's actual content inset.
        padding: isSelected
            ? const EdgeInsets.all(2.5)
            : EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1D),
          borderRadius: BorderRadius.circular(30.r),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.white12,
            width: 1.5,
          ),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [
                    Color(0xFF56B9FF),
                    Color(0xFF8A5BFF),
                    Color(0xFFE63F8D),
                  ],
                )
              : null,
        ),
        child: Container(
          padding: isSelected
              ? EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h)
              : EdgeInsets.zero,
          decoration: isSelected
              ? BoxDecoration(
                  color: const Color(0xFF1A1A1D),
                  borderRadius: BorderRadius.circular(26.r),
                )
              : null,
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 22.sp),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  option.label,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 24.w,
                height: 24.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF6D6D6D),
                    width: 1.5,
                  ),
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [
                            Color(0xFF56B9FF),
                            Color(0xFF8A5BFF),
                            Color(0xFFE63F8D),
                          ],
                        )
                      : null,
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAboutMeBottomSheet(BuildContext context) {
    final provider =
        widget.provider ??
        Provider.of<SocialCreateProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28.r),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 12.h),

                    Container(
                      width: 60.w,
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Icon(
                              Icons.arrow_back_outlined,
                              color: Colors.white,
                              size: 22.sp,
                            ),
                          ),

                          SizedBox(width: 12.w),

                          Text(
                            "About me",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 18.h),

                    Divider(color: Colors.white10, height: 1),

                    Flexible(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 15,
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: EdgeInsets.all(18.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A1A1D),
                                  borderRadius: BorderRadius.circular(18.r),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Show an intro of yourself and your LIVE.',
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 16.sp,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                    Switch(
                                      value: provider.aboutMeEnabled,
                                      onChanged: (v) async {
                                        provider.setAboutMeEnabled(v);
                                        setModalState(() {});
                                        await _updateLiveSettings();
                                      },
                                      activeThumbColor: Colors.white,
                                      activeTrackColor: const Color(0xFF34C759),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 24.h),

                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Introduction',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18.sp,
                                  ),
                                ),
                              ),

                              SizedBox(height: 14.h),

                              Container(
                                height: 120.h,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 18.w,
                                  vertical: 14.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A1A1D),
                                  borderRadius: BorderRadius.circular(18.r),
                                ),
                                child: TextField(
                                  controller: provider.aboutMeController,
                                  maxLines: null,
                                  expands: true,
                                  cursorColor: Colors.white,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w400,
                                    height: 1.5,
                                  ),
                                  decoration: InputDecoration(
                                    isCollapsed: true,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                    errorBorder: InputBorder.none,
                                    focusedErrorBorder: InputBorder.none,
                                    hintText:
                                        "Lorem ipsum dolor sit amet consectetur.\nCursus turpis tincidunt gravida volutpat aliquam.",
                                    hintStyle: GoogleFonts.poppins(
                                      color: const Color(0xFF8E8E93),
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w400,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 30.h),

                              GestureDetector(
                                onTap: () async {
                                  debugPrint("");
                                  debugPrint(
                                    "========== ABOUT UPDATE ==========",
                                  );
                                  debugPrint(widget.liveId);

                                  final provider =
                                      widget.provider ??
                                      Provider.of<SocialCreateProvider>(
                                        context,
                                        listen: false,
                                      );

                                  debugPrint(provider.aboutMeController.text);
                                  debugPrint(
                                    provider.aboutMeEnabled.toString(),
                                  );

                                  FocusScope.of(context).unfocus();

                                  await _updateLiveSettings();

                                  if (!mounted) return;

                                  Navigator.pop(context);
                                },
                                child: Container(
                                  width: double.infinity,
                                  height: 52.h,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16.r),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF299FF1),
                                        Color(0xFFB33BC2),
                                        Color(0xFFF9246B),
                                      ],
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "Save",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontSize: 18.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 8.h),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAnnouncementBottomSheet(BuildContext context) {
    final liveProvider =
        widget.liveProvider ??
        Provider.of<SocialMediaLiveProvider>(context, listen: false);

    final controller = TextEditingController(
      text: liveProvider.announcementText ?? '',
    );
    bool isEnabled = liveProvider.announcementEnabled;
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28.r),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 12.h),

                    Container(
                      width: 60.w,
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Icon(
                              Icons.arrow_back_outlined,
                              color: Colors.white,
                              size: 22.sp,
                            ),
                          ),

                          SizedBox(width: 12.w),

                          Text(
                            "Announcement",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                            ),
                          ),

                          Spacer(),

                          Switch(
                            value: isEnabled,
                            onChanged: (v) {
                              setModalState(() => isEnabled = v);
                            },
                            activeThumbColor: Colors.white,
                            activeTrackColor: const Color(0xFF34C759),
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: const Color(0xFF3A3A3A),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 18.h),

                    Divider(color: Colors.white10, height: 1),

                    Flexible(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 15,
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Pin your announcement',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18.sp,
                                  ),
                                ),
                              ),

                              SizedBox(height: 14.h),

                              Container(
                                height: 160.h,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 18.w,
                                  vertical: 14.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A1A1D),
                                  borderRadius: BorderRadius.circular(18.r),
                                ),
                                child: TextField(
                                  controller: controller,
                                  maxLines: null,
                                  expands: true,
                                  // Matches the backend's 200-char cap so
                                  // Save can't fail validation over length.
                                  maxLength: 200,
                                  cursorColor: Colors.white,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w400,
                                    height: 1.5,
                                  ),
                                  decoration: InputDecoration(
                                    isCollapsed: true,
                                    counterText: '',
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                    errorBorder: InputBorder.none,
                                    focusedErrorBorder: InputBorder.none,
                                    hintText:
                                        "Lorem ipsum dolor sit amet consectetur.\nCursus turpis tincidunt gravida volutpat aliquam. Ipsum amet dictum accumsan ac nibh velit eleifend volutpat eget.",
                                    hintStyle: GoogleFonts.poppins(
                                      color: const Color(0xFF8E8E93),
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w400,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 30.h),

                              GestureDetector(
                                onTap: isSaving
                                    ? null
                                    : () async {
                                        final text = controller.text.trim();

                                        setModalState(() => isSaving = true);

                                        FocusScope.of(context).unfocus();

                                        final success = await liveProvider
                                            .sendAnnouncement(
                                              text: text,
                                              enabled:
                                                  isEnabled && text.isNotEmpty,
                                            );

                                        if (!success && context.mounted) {
                                          setModalState(() => isSaving = false);
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Failed to update announcement',
                                              ),
                                            ),
                                          );
                                          return;
                                        }

                                        if (!context.mounted) return;

                                        Navigator.pop(context);
                                      },
                                child: Container(
                                  width: double.infinity,
                                  height: 52.h,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16.r),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF299FF1),
                                        Color(0xFFB33BC2),
                                        Color(0xFFF9246B),
                                      ],
                                    ),
                                  ),
                                  child: Center(
                                    child: isSaving
                                        ? SizedBox(
                                            width: 20.w,
                                            height: 20.w,
                                            child:
                                                const CircularProgressIndicator(
                                                  color: Colors.white,
                                                  strokeWidth: 2,
                                                ),
                                          )
                                        : Text(
                                            "Save",
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 8.h),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showRankingBottomSheet(BuildContext context) {
    final provider =
        widget.provider ??
        Provider.of<SocialCreateProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.35,
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              ),
              child: Column(
                children: [
                  SizedBox(height: 12.h),

                  Container(
                    width: 60.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),

                  SizedBox(height: 20.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Icon(
                            Icons.arrow_back_outlined,
                            color: Colors.white,
                            size: 22.sp,
                          ),
                        ),

                        SizedBox(width: 12.w),

                        Text(
                          "Ranking",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  Divider(color: Colors.white10, height: 1),

                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Container(
                      padding: EdgeInsets.all(18.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1D),
                        borderRadius: BorderRadius.circular(18.r),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'LIVE creator ranking',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 17.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),

                                SizedBox(height: 6.h),

                                Text(
                                  "Show your username and activity on LIVE creator rankings. This doesn't affect LIVE campaigns.",
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF9D9D9D),
                                    fontSize: 14.sp,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(width: 12.w),

                          // Switch(
                          //   value: provider.rankingEnabled,
                          //   onChanged: (value) {
                          //     provider.setRankingEnabled(
                          //       value,
                          //     );
                          //     setModalState(() {});
                          //   },
                          //   activeColor: Colors.white,
                          //   activeTrackColor:
                          //   const Color(0xFF34C759),
                          //   inactiveThumbColor:
                          //   Colors.white,
                          //   inactiveTrackColor:
                          //   const Color(0xFF3A3A3A),
                          // ),
                          Switch(
                            value: provider.rankingEnabled,
                            onChanged: (value) async {
                              debugPrint("");
                              debugPrint("========== RANKING ==========");
                              debugPrint(
                                "Old Value : ${provider.rankingEnabled}",
                              );
                              debugPrint("New Value : $value");

                              provider.setRankingEnabled(value);

                              setModalState(() {});

                              await _updateLiveSettings();

                              debugPrint(
                                "========== RANKING UPDATED ==========",
                              );
                            },
                            activeThumbColor: Colors.white,
                            activeTrackColor: const Color(0xFF34C759),
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: const Color(0xFF3A3A3A),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCommentSettingsBottomSheet(BuildContext context) {
    final provider =
        widget.provider ??
        Provider.of<SocialCreateProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.50,
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              ),
              child: SafeArea(
                // <-- respects safe areas on all devices
                top: false,
                child: Column(
                  children: [
                    SizedBox(height: 12.h),

                    Container(
                      width: 60.w,
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                    ),

                    SizedBox(height: 20.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Icon(
                              Icons.arrow_back_outlined,
                              color: Colors.white,
                              size: 22.sp,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            "Comment settings",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 18.h),

                    Divider(color: Colors.white10, height: 1),

                    /// SCROLLABLE CONTENT — fixes overflow on smaller screens/text scaling
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(0, 16.h, 0, 16.h),
                        child: Column(
                          children: [
                            /// ALLOW COMMENTS
                            _commentCard(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "Allow comments",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                  ),
                                  Switch(
                                    value: provider.allowComments,
                                    onChanged: (value) async {
                                      debugPrint("");
                                      debugPrint(
                                        "========== ALLOW COMMENTS ==========",
                                      );
                                      debugPrint(
                                        "Old : ${provider.allowComments}",
                                      );
                                      debugPrint("New : $value");

                                      provider.setAllowComments(value);

                                      setModalState(() {});

                                      await _updateLiveSettings();

                                      debugPrint(
                                        "========== ALLOW COMMENTS UPDATED ==========",
                                      );
                                    },
                                    activeThumbColor: Colors.white,
                                    activeTrackColor: const Color(0xFF34C759),
                                    inactiveThumbColor: Colors.white,
                                    inactiveTrackColor: const Color(0xFF3A3A3A),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 12.h),

                            /// FILTER COMMENTS
                            _commentCard(
                              onTap: () {
                                _showFilterCommentsBottomSheet(context);
                              },
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "Filter comments",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    (provider.potentiallyUnkindComments ||
                                            provider.communityFlaggedComments)
                                        ? "ON"
                                        : "OFF",
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 15.sp,
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    color: Colors.white,
                                    size: 18.sp,
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 12.h),

                            /// MUTE DURATION
                            _commentCard(
                              onTap: () {
                                _showMuteDurationBottomSheet(context);
                              },
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "Mute duration",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    provider.muteDuration,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white70,
                                      fontSize: 15.sp,
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    color: Colors.white,
                                    size: 18.sp,
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 12.h),

                            /// BLOCK KEYWORDS
                            _commentCard(
                              onTap: () {
                                _showBlockKeywordsBottomSheet(context);
                              },
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "Block keywords",
                                      style: GoogleFonts.poppins(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    color: Colors.white,
                                    size: 18.sp,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _commentCard({required Widget child, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 12.w),
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1D),
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: child,
      ),
    );
  }

  void _showFilterCommentsBottomSheet(BuildContext context) {
    final provider =
        widget.provider ??
        Provider.of<SocialCreateProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.55,
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              ),
              child: Column(
                children: [
                  SizedBox(height: 12.h),

                  Container(
                    width: 60.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),

                  SizedBox(height: 20.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Icon(
                            Icons.arrow_back_outlined,
                            color: Colors.white,
                            size: 22.sp,
                          ),
                        ),

                        SizedBox(width: 12.w),

                        Text(
                          "Filter comments",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  Divider(color: Colors.white10, height: 1),

                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Select the comments you want to filter from your LIVE.",
                        style: GoogleFonts.poppins(
                          color: const Color(0xFFA0A0A0),
                          fontSize: 15.sp,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),

                  /// CARD 1
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 12.w),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1D),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Potentially unkind comments",
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),

                              SizedBox(height: 8.h),

                              Text(
                                "This can include spam and comments that are suggestive, meanspirited or stereotyping towards another group.",
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF9D9D9D),
                                  fontSize: 14.sp,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(width: 12.w),

                        Checkbox(
                          value: provider.potentiallyUnkindComments,

                          onChanged: (value) async {
                            debugPrint("");
                            debugPrint("========== FILTER UNKIND ==========");
                            debugPrint(
                              "Old : ${provider.potentiallyUnkindComments}",
                            );
                            debugPrint("New : ${value ?? false}");

                            provider.setPotentiallyUnkindComments(
                              value ?? false,
                            );

                            setModalState(() {});

                            await _updateLiveSettings();

                            debugPrint("========== FILTER UPDATED ==========");
                          },

                          activeColor: const Color(0xFFC63DFF),
                          checkColor: Colors.white,
                          side: const BorderSide(color: Colors.white24),
                          shape: const CircleBorder(),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 12.h),

                  /// CARD 2
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 12.w),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1D),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Community flagged comments",
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),

                              SizedBox(height: 8.h),

                              Text(
                                "These are comments similar to those our community has previously flagged, but don't violate our community guidelines.",
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF9D9D9D),
                                  fontSize: 14.sp,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(width: 12.w),

                        Checkbox(
                          value: provider.communityFlaggedComments,

                          onChanged: (value) async {
                            debugPrint("");
                            debugPrint(
                              "========== COMMUNITY FLAGGED ==========",
                            );
                            debugPrint(
                              "Old : ${provider.communityFlaggedComments}",
                            );
                            debugPrint("New : ${value ?? false}");

                            provider.setCommunityFlaggedComments(
                              value ?? false,
                            );

                            setModalState(() {});

                            await _updateLiveSettings();

                            debugPrint(
                              "========== COMMUNITY UPDATED ==========",
                            );
                          },

                          activeColor: const Color(0xFFC63DFF),
                          checkColor: Colors.white,
                          side: const BorderSide(color: Colors.white24),
                          shape: const CircleBorder(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showMuteDurationBottomSheet(BuildContext context) {
    final provider =
        widget.provider ??
        Provider.of<SocialCreateProvider>(context, listen: false);

    // final options = [
    //   "5 seconds",
    //   "30 seconds",
    //   "1 minute",
    //   "5 minute",
    //   "Entire LIVE",
    // ];

    final options = [
      "5 seconds",
      "30 seconds",
      "1 min",
      "5 min",
      "Entire LIVE",
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.62,
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              ),
              child: Column(
                children: [
                  SizedBox(height: 12.h),

                  Container(
                    width: 60.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),

                  SizedBox(height: 20.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Icon(
                            Icons.arrow_back_outlined,
                            color: Colors.white,
                            size: 22.sp,
                          ),
                        ),

                        SizedBox(width: 12.w),

                        Text(
                          "Mute",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  Divider(color: Colors.white10, height: 1),

                  SizedBox(height: 18.h),

                  Expanded(
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      itemCount: options.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        final item = options[index];

                        final isSelected = provider.muteDuration == item;

                        return InkWell(
                          borderRadius: BorderRadius.circular(18.r),
                          onTap: () async {
                            debugPrint("");
                            debugPrint("========== MUTE DURATION ==========");
                            debugPrint("Old : ${provider.muteDuration}");
                            debugPrint("New : $item");

                            provider.setMuteDuration(item);

                            setModalState(() {});

                            await _updateLiveSettings();

                            debugPrint("========== MUTE UPDATED ==========");
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 16.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1A1D),
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),

                                Container(
                                  width: 28.w,
                                  height: 28.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.transparent
                                          : Colors.white24,
                                      width: 1.5,
                                    ),
                                    gradient: isSelected
                                        ? const LinearGradient(
                                            colors: [
                                              Color(0xFF4D7CFF),
                                              Color(0xFFC63DFF),
                                              Color(0xFFFF4DA6),
                                            ],
                                          )
                                        : null,
                                  ),
                                  child: isSelected
                                      ? Center(
                                          child: Container(
                                            width: 14.w,
                                            height: 14.w,
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  SizedBox(height: 12.h),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showBlockKeywordsBottomSheet(BuildContext context) {
    final provider =
        widget.provider ??
        Provider.of<SocialCreateProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.70,
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              ),
              child: Column(
                children: [
                  SizedBox(height: 12.h),

                  Container(
                    width: 60.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),

                  SizedBox(height: 20.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Icon(
                            Icons.arrow_back_outlined,
                            color: Colors.white,
                            size: 22.sp,
                          ),
                        ),

                        SizedBox(width: 12.w),

                        Text(
                          "Block keywords",
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18.h),

                  Divider(color: Colors.white10, height: 1),

                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: TextField(
                      controller: provider.blockKeywordController,
                      cursorColor: Colors.white,
                      style: GoogleFonts.poppins(color: Colors.white),
                      textInputAction: TextInputAction.done,
                      // onSubmitted: (value) {
                      //   provider.addBlockedKeyword(value);
                      //
                      //   provider.blockKeywordController.clear();
                      //
                      //   setModalState(() {});
                      // },
                      onSubmitted: (value) async {
                        final keyword = value.trim();

                        if (keyword.isEmpty) {
                          return;
                        }

                        debugPrint("");
                        debugPrint("========== ADD BLOCK KEYWORD ==========");
                        debugPrint("Keyword : $keyword");

                        provider.addBlockedKeyword(keyword);

                        provider.blockKeywordController.clear();

                        setModalState(() {});

                        await _updateLiveSettings();

                        debugPrint("========== BLOCK KEYWORD ADDED ==========");
                      },
                      decoration: InputDecoration(
                        hintText: "Type a keyword and hit enter",
                        hintStyle: GoogleFonts.poppins(
                          color: const Color(0xFF8E8E93),
                        ),
                        filled: true,
                        fillColor: const Color(0xFF111111),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 16.h,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18.r),
                          borderSide: BorderSide(color: Colors.white12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18.r),
                          borderSide: BorderSide(color: Colors.white24),
                        ),
                      ),
                    ),
                  ),

                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Wrap(
                          spacing: 10.w,
                          runSpacing: 10.h,
                          children: provider.blockedKeywords
                              .map(
                                (keyword) => Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 10.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF171717),
                                    borderRadius: BorderRadius.circular(30.r),
                                    border: Border.all(color: Colors.white12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        keyword,
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 15.sp,
                                        ),
                                      ),

                                      SizedBox(width: 8.w),

                                      GestureDetector(
                                        // onTap: () {
                                        //   provider
                                        //       .removeBlockedKeyword(
                                        //     keyword,
                                        //   );
                                        //
                                        //   setModalState(() {});
                                        // },
                                        onTap: () async {
                                          debugPrint("");
                                          debugPrint(
                                            "========== REMOVE BLOCK KEYWORD ==========",
                                          );
                                          debugPrint("Keyword : $keyword");

                                          provider.removeBlockedKeyword(
                                            keyword,
                                          );

                                          setModalState(() {});

                                          await _updateLiveSettings();

                                          debugPrint(
                                            "========== BLOCK KEYWORD REMOVED ==========",
                                          );
                                        },
                                        child: Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 18.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
