import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/referral_program/widgets/invite_friends_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/referral_program/widgets/referral_widgets.dart';
import 'package:provider/provider.dart';

import '../controller/referral_controller.dart';

class ReferralPage extends StatefulWidget {
  const ReferralPage({super.key});

  @override
  State<ReferralPage> createState() => _ReferralPageState();
}

class _ReferralPageState extends State<ReferralPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<ReferralController>().loadReferralData();
    });
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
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
              child: _buildBody(context, controller),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ReferralController controller) {
    if (controller.isLoading &&
        controller.rewards == null &&
        controller.referralCode == null) {
      return _buildReferralShimmer();
    }

    if (controller.errorMessage != null &&
        controller.rewards == null &&
        controller.referralCode == null) {
      return _buildErrorState(context, controller);
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(left: 12.w, right: 12.w, top: 4.h, bottom: 40.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),

          SizedBox(height: 16.h),

          ReferralHeroSection(rewardAmount: 20),

          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              final rewards = controller.rewards;

              if (rewards == null) {
                return;
              }

              context.push(AppRoutes.referralRewards, extra: rewards);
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
            onCopy: () => _copyReferralLink(controller.shareLink),
          ),

          SizedBox(height: 20.h),

          ReferralInviteButton(onTap: () => _shareReferral(controller)),

          SizedBox(height: 10.h),

          _buildHowItWorks(context),

          SizedBox(height: 20.h),

          ReferralInfoCard(
            icon: Icons.emoji_events_rounded,
            iconColor: const Color(0xffffc107),
            title: 'Leaderboard',
            subtitle: 'See the referral leaderboard.',
            onTap: () {
              context.push(AppRoutes.referralLeaderboard);
            },
            useEmojiIcon: true,
          ),

          SizedBox(height: 18.h),

          ReferralInfoCard(
            icon: Icons.help_outline_rounded,
            title: 'FAQ',
            subtitle: 'Get answer of all your questions.',
            onTap: () {
              context.push(AppRoutes.referralFaq, extra: controller);
            },
          ),
        ],
      ),
    );
  }

  // =========================================================
  // REFERRAL SHIMMER
  // =========================================================

  Widget _buildReferralShimmer() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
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
              _buildShimmerHeader(),

              SizedBox(height: 16.h),

              _buildShimmerHero(),

              SizedBox(height: 12.h),

              _buildShimmerEarnedCard(),

              SizedBox(height: 12.h),

              _buildShimmerStatsCard(),

              SizedBox(height: 18.h),

              _buildShimmerText(width: 110.w, height: 17.h),

              SizedBox(height: 10.h),

              _buildShimmerReferralLink(),

              SizedBox(height: 20.h),

              _buildShimmerButton(),

              SizedBox(height: 10.h),

              Center(
                child: _buildShimmerText(width: 115.w, height: 16.h),
              ),

              SizedBox(height: 20.h),

              _buildShimmerInfoCard(),

              SizedBox(height: 18.h),

              _buildShimmerInfoCard(),
            ],
          ),
        );
      },
    );
  }

  // =========================================================
  // SHIMMER HEADER
  // =========================================================

  Widget _buildShimmerHeader() {
    return SizedBox(
      height: 54.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: _buildShimmerCircle(28.w),
          ),
          _buildShimmerText(width: 150.w, height: 20.h),
        ],
      ),
    );
  }

  // =========================================================
  // SHIMMER HERO
  // =========================================================

  Widget _buildShimmerHero() {
    return SizedBox(
      width: double.infinity,
      height: 165.h,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildShimmerText(width: 180.w, height: 18.h),

              SizedBox(height: 7.h),

              _buildShimmerText(width: 155.w, height: 18.h),

              SizedBox(height: 14.h),

              _buildShimmerText(width: 105.w, height: 44.h, radius: 8.r),

              SizedBox(height: 10.h),

              _buildShimmerText(width: 180.w, height: 13.h),

              SizedBox(height: 6.h),

              _buildShimmerText(width: 150.w, height: 13.h),

              SizedBox(height: 6.h),

              _buildShimmerText(width: 95.w, height: 13.h),
            ],
          ),

          Positioned(
            right: 18.w,
            top: 25.h,
            child: _buildShimmerBox(width: 112.w, height: 112.w, radius: 18.r),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // EARNED CARD
  // =========================================================

  Widget _buildShimmerEarnedCard() {
    return _buildShimmerBox(width: double.infinity, height: 74.h, radius: 16.r);
  }

  // =========================================================
  // STATS CARD
  // =========================================================

  Widget _buildShimmerStatsCard() {
    return Container(
      width: double.infinity,
      height: 105.h,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: const Color(0xff151515),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Expanded(child: _buildShimmerStatItem()),
          _buildShimmerDivider(),
          Expanded(child: _buildShimmerStatItem()),
          _buildShimmerDivider(),
          Expanded(child: _buildShimmerStatItem()),
        ],
      ),
    );
  }

  Widget _buildShimmerStatItem() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildShimmerCircle(30.w),

        SizedBox(height: 8.h),

        _buildShimmerBox(width: 58.w, height: 13.h, radius: 5.r),

        SizedBox(height: 6.h),

        _buildShimmerBox(width: 72.w, height: 11.h, radius: 5.r),
      ],
    );
  }

  Widget _buildShimmerDivider() {
    return Container(width: 1.w, height: 52.h, color: const Color(0xff303030));
  }

  // =========================================================
  // REFERRAL LINK
  // =========================================================

  Widget _buildShimmerReferralLink() {
    return Row(
      children: [
        Expanded(
          child: _buildShimmerBox(height: 55.h, radius: 13.r),
        ),

        SizedBox(width: 6.w),

        _buildShimmerBox(width: 74.w, height: 55.h, radius: 13.r),
      ],
    );
  }

  // =========================================================
  // BUTTON
  // =========================================================

  Widget _buildShimmerButton() {
    return _buildShimmerBox(width: double.infinity, height: 54.h, radius: 14.r);
  }

  // =========================================================
  // INFO CARD
  // =========================================================

  Widget _buildShimmerInfoCard() {
    return _buildShimmerBox(width: double.infinity, height: 90.h, radius: 16.r);
  }

  // =========================================================
  // SHIMMER TEXT
  // =========================================================

  Widget _buildShimmerText({
    required double width,
    required double height,
    double? radius,
  }) {
    return _buildShimmerBox(
      width: width,
      height: height,
      radius: radius ?? 6.r,
    );
  }

  // =========================================================
  // SHIMMER CIRCLE
  // =========================================================

  Widget _buildShimmerCircle(double size) {
    return _buildShimmerBox(width: size, height: size, radius: size / 2);
  }

  // =========================================================
  // ANIMATED SHIMMER BOX
  // =========================================================

  Widget _buildShimmerBox({
    double? width,
    required double height,
    required double radius,
  }) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        final double value = _shimmerController.value;

        final double slide = -1.5 + (value * 3.0);

        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (Rect bounds) {
            return LinearGradient(
              begin: Alignment(slide, 0),
              end: Alignment(slide + 1.2, 0),
              colors: const [
                Color(0xff101010),
                Color(0xff2E2E2E),
                Color(0xff101010),
              ],
              stops: const [0.0, 0.5, 1.0],
            ).createShader(bounds);
          },
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: const Color(0xff161616),
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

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

  // =========================================================
  // HOW IT WORKS
  // =========================================================

  Widget _buildHowItWorks(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.push(AppRoutes.referralHowItWorks);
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

  // =========================================================
  // ERROR STATE
  // =========================================================

  Widget _buildErrorState(BuildContext context, ReferralController controller) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 30.w),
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
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 11.h),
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

  // =========================================================
  // COPY REFERRAL LINK
  // =========================================================

  Future<void> _copyReferralLink(String link) async {
    if (link.trim().isEmpty) {
      _showMessage('Referral link is not available.');
      return;
    }

    await Clipboard.setData(ClipboardData(text: link));

    if (!mounted) return;

    _showMessage('Referral link copied.');
  }

  // =========================================================
  // SHARE REFERRAL
  // =========================================================

  Future<void> _shareReferral(ReferralController controller) async {
    final link = controller.shareLink;

    if (link.trim().isEmpty) {
      _showMessage('Referral link is not available.');
      return;
    }

    final String message = controller.shareMessage.isNotEmpty
        ? controller.shareMessage
        : 'Join Allneeda using my referral link and get rewarded!\n\n$link';

    await InviteFriendsBottomSheet.show(
      context,
      shareText: message,
      title: controller.shareTitle.isNotEmpty
          ? controller.shareTitle
          : 'Join Allneeda',
    );
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xff1C1C1E),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      );
  }
}
