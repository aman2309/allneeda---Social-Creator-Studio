import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/referral_program/widgets/referral_widgets.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../controller/referral_controller.dart';

class ReferralPage extends StatefulWidget {
  const ReferralPage({super.key});

  @override
  State<ReferralPage> createState() => _ReferralPageState();
}

class _ReferralPageState extends State<ReferralPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<ReferralController>().loadReferralData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReferralController>(
      builder: (context, controller, _) {
        return Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: RefreshIndicator(
              color: const Color(0xffFF1D73),
              backgroundColor: const Color(0xff111111),
              onRefresh: controller.refreshReferralData,
              child: _buildBody(
                context,
                controller,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(
      BuildContext context,
      ReferralController controller,
      ) {
    if (controller.isLoading &&
        controller.rewards == null &&
        controller.referralCode == null) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xffFF1D73),
          strokeWidth: 2,
        ),
      );
    }

    if (controller.errorMessage != null &&
        controller.rewards == null &&
        controller.referralCode == null) {
      return _buildErrorState(
        context,
        controller,
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        left: 12.w,
        right: 12.w,
        top: 4.h,
        bottom: 40.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),

          SizedBox(height: 16.h),

          ReferralHeroSection(
            rewardAmount: 20,
          ),

          // ReferralEarnedCard(
          //   amount: controller.totalEarned,
          //   currency: controller.currency,
          // ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              final rewards = controller.rewards;

              if (rewards == null) {
                return;
              }

              context.push(
                AppRoutes.referralRewards,
                extra: rewards,
              );
            },
            child: ReferralEarnedCard(
              amount: controller.totalEarned,
              currency: controller.currency,
            ),
          ),

          SizedBox(height: 12.h),

          ReferralStatsCard(
            friendsJoined: controller.friendsJoined,
            totalEarned: controller.totalEarned,
            availableBalance: controller.availableBalance,
            currency: controller.currency,
          ),

          SizedBox(height: 18.h),

          Text(
            'Referral link',
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: 10.h),

          ReferralLinkField(
            link: controller.shareLink,
            onCopy: () => _copyReferralLink(
              controller.shareLink,
            ),
          ),

          SizedBox(height: 20.h),

          ReferralInviteButton(
            onTap: () => _shareReferral(
              controller,
            ),
          ),

          SizedBox(height: 10.h),

          _buildHowItWorks(context),

          SizedBox(height: 20.h),


          ReferralInfoCard(
            icon: Icons.emoji_events_rounded,
            iconColor: const Color(0xffffc107),
            title: 'Leaderboard',
            subtitle: 'See the referral leaderboard.',
            onTap: () {
              context.push(
                AppRoutes.referralLeaderboard,
              );
            },
            useEmojiIcon: true,
          ),
          SizedBox(height: 18.h),

          ReferralInfoCard(
            icon: Icons.help_outline_rounded,
            title: 'FAQ',
            subtitle: 'Get answer of all your questions.',
            onTap: () {
              // TODO:
              // Navigate to referral FAQ page
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 54.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                context.pop();
              },
              child: SizedBox(
                width: 40.w,
                height: 40.w,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 26.w,
                  ),
                ),
              ),
            ),
          ),

          Text(
            'Referral program',
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHowItWorks(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.push(
          AppRoutes.referralHowItWorks,
        );
      },
      child: Center(
        child: Text(
          'How it works ?',
          style: AppTypography.bodyMedium.copyWith(
            color: const Color(0xffFF1D73),
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
  Widget _buildErrorState(
      BuildContext context,
      ReferralController controller,
      ) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 30.w,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Colors.white54,
              size: 42.w,
            ),

            SizedBox(height: 14.h),

            Text(
              'Unable to load referral details.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),

            SizedBox(height: 8.h),

            Text(
              controller.errorMessage ?? '',
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white54,
                fontSize: 13.sp,
              ),
            ),

            SizedBox(height: 20.h),

            GestureDetector(
              onTap: controller.loadReferralData,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 24.w,
                  vertical: 11.h,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xffFF1D73),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  'Retry',
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyReferralLink(
      String link,
      ) async {
    if (link.trim().isEmpty) {
      _showMessage(
        'Referral link is not available.',
      );
      return;
    }

    await Clipboard.setData(
      ClipboardData(text: link),
    );

    if (!mounted) return;

    _showMessage(
      'Referral link copied.',
    );
  }

  Future<void> _shareReferral(
      ReferralController controller,
      ) async {
    final link = controller.shareLink;

    if (link.trim().isEmpty) {
      _showMessage(
        'Referral link is not available.',
      );
      return;
    }

    final String message = controller.shareMessage.isNotEmpty
        ? controller.shareMessage
        : 'Join Allneeda using my referral link and get rewarded!\n\n$link';

    await Share.share(
      message,
      subject: controller.shareTitle,
    );
  }

  void _showMessage(
      String message,
      ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xff1C1C1E),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.symmetric(
            horizontal: 20.w,
            vertical: 16.h,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
  }
}