import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../../features/referral/presentation/providers/referral_provider.dart';
import '../../../../widgets/error/error_widget.dart';
import 'social_invite_send_to_bottom_sheet.dart';

class SocialInviteReferPage extends StatefulWidget {
  const SocialInviteReferPage({
    super.key,
    this.shareText = '',
    this.realPostId,
    this.thumbnailUrl,
    this.title,
  });

  final String shareText;
  final int? realPostId;
  final String? thumbnailUrl;
  final String? title;

  @override
  State<SocialInviteReferPage> createState() => _SocialInviteReferPageState();
}

class _SocialInviteReferPageState extends State<SocialInviteReferPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ReferralProvider>().loadScreen();
    });
  }

  void _showSendToBottomSheet(BuildContext context, ReferralProvider provider) {
    final shareText = widget.shareText.isNotEmpty
        ? widget.shareText
        : provider.shareInfo?.shareMessage ?? '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SocialInviteSendToBottomSheet(
        shareText: shareText,
        realPostId: widget.realPostId,
        thumbnailUrl: widget.thumbnailUrl,
        title: widget.title,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReferralProvider>(
      builder: (context, provider, _) {
        final screen = provider.screenData?.screen;
        final card = screen?.card;

        return Scaffold(
          backgroundColor: Colors.black,
          body: Column(
            children: [
              _Header(title: screen?.title ?? 'Share & Earn'),
              SizedBox(height: 20.h),
              if (provider.isLoadingScreen)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                )
              else if (provider.error != null && provider.screenData == null)
                Expanded(
                  child: AppErrorWidget(
                    failure: provider.error!,
                    onRetry: () => provider.loadScreen(forceRefresh: true),
                  ),
                )
              else
                Center(
                  child: _InviteCard(
                    title:
                        card?.title ?? 'Invite Friends & Get Referral Points',
                    description:
                        card?.description ??
                        'Invite your friends and earn referral points',
                    buttonText: card?.buttonText ?? 'Invite Friends',
                    onInvite: () => _showSendToBottomSheet(context, provider),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22.w, 49.h, 22.w, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              height: 40.w,
              width: 40.w,
              padding: EdgeInsets.all(2.h),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(1000.r),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 24.w,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            title,
            style: GoogleFonts.roboto(
              fontSize: 18.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              height: 16.h / 18.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard({
    required this.title,
    required this.description,
    required this.buttonText,
    required this.onInvite,
  });

  final String title;
  final String description;
  final String buttonText;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          width: 328.w,
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0),
                blurRadius: 63.r,
                offset: Offset(0, 63.h),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.01),
                blurRadius: 58.r,
                offset: Offset(0, 58.h),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10.r,
                offset: Offset(0, 10.h),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 20.r,
                offset: Offset(0, 20.h),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: 228.h,
                width: 228.w,
                child: SvgPicture.asset(
                  'assets/images/illustrations/invite_reward.svg',
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.fjallaOne(
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                  height: 22.h / 19.sp,
                ),
              ),
              SizedBox(height: 8.h),
              SizedBox(
                width: 228.w,
                child: Text(
                  description,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFDDDDDD),
                    height: 21.h / 13.sp,
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              GestureDetector(
                onTap: onInvite,
                child: Container(
                  width: 150.w,
                  height: 35.h,
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF467E), Color(0xFFFF9557)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: const Color(0xFF8F8484),
                      width: 1.w,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      buttonText,
                      style: GoogleFonts.inter(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                        height: 21.h / 13.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
