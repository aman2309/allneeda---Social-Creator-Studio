import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class ReferralHowItWorksPage extends StatelessWidget {
  const ReferralHowItWorksPage({
    super.key,
  });

  static const Color _darkCard = Color(0xff111111);
  static const Color _border = Color(0xff303030);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(
                  left: 18.w,
                  right: 18.w,
                  top: 4.h,
                  bottom: 24.h,
                ),
                child: Column(
                  children: [
                    _buildSubtitle(),

                    SizedBox(height: 34.h),

                    _buildSteps(),

                    _buildMilestoneCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 58.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  context.pop();
                },
                child: SizedBox(
                  width: 42.w,
                  height: 42.w,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 25.w,
                    ),
                  ),
                ),
              ),
            ),
          ),

          Text(
            'How it works',
            style: AppTypography.bodyMedium.copyWith(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SUBTITLE
  // ============================================================

  Widget _buildSubtitle() {
    return Text(
      'it’s simple, easy & rewarding!',
      textAlign: TextAlign.center,
      style: AppTypography.bodyMedium.copyWith(
        color: const Color(0xffA8A8A8),
        fontSize: 16.sp,
        fontWeight: FontWeight.w700,
        height: 1.15,
      ),
    );
  }

  // ============================================================
  // STEPS
  // ============================================================

  Widget _buildSteps() {
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          _ReferralStep(
            number: '1',
            title: 'Share your link',
            description:
            'Share your unique referral'
                'link with friends through any'
                'platform.',
            imagePath:
            'assets/images/social/referral_share.png',
          ),

          _ReferralStep(
            number: '2',
            title: 'Friends joins',
            description:
            'Your friend signs up on'
                'Allneeda using your link and'
                'verifies their account.',
            imagePath:
            'assets/images/social/referral_friends.png',
          ),

          _ReferralStep(
            number: '3',
            title: 'You both get rewarded',
            description:
            'You get \$20 into your wallet'
                'and your friend gets \$10 as a'
                'welcome bonus.',
            imagePath:
            'assets/images/social/referral_reward.png',
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MILESTONES
  // ============================================================

  Widget _buildMilestoneCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 12.w,
        vertical: 5.h,
      ),
      decoration: BoxDecoration(
        color: _darkCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: _border,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _MilestoneRow(
            imagePath:
            'assets/images/social/referral_friends.png',
            title: 'Invite 5 friends',
            subtitle: 'Get extra \$10 bonus',
            amount: '\$10',
          ),

          _buildDivider(),

          _MilestoneRow(
            imagePath:
            'assets/images/social/referral_friends.png',
            title: 'Invite 20 friends',
            subtitle: 'Get extra \$50 bonus',
            amount: '\$50',
          ),

          _buildDivider(),

          _MilestoneRow(
            imagePath:
            'assets/images/social/referral_friends.png',
            title: 'Invite 50 friends',
            subtitle: 'Get extra \$150 bonus',
            amount: '\$150',
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.only(
        left: 2.w,
        right: 2.w,
      ),
      child: Container(
        height: 1,
        color: const Color(0xff292929),
      ),
    );
  }
}

// ==================================================================
// REFERRAL STEP
// ==================================================================

class _ReferralStep extends StatelessWidget {
  const _ReferralStep({
    required this.number,
    required this.title,
    required this.description,
    required this.imagePath,
  });

  final String number;
  final String title;
  final String description;
  final String imagePath;

  static const Color _pink = Color(0xffFF1D73);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 171.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // --------------------------------------------------------
          // VERTICAL GRADIENT LINE
          // --------------------------------------------------------

          Positioned(
            left: 8.w,
            top: 48.h,
            bottom: 18.h,
            child: Container(
              width: 40.w,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xffFF1D73),
                    Color(0xff3D001B),
                  ],
                ),
              ),
            ),
          ),

          // --------------------------------------------------------
          // NUMBER CIRCLE
          // --------------------------------------------------------

          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: _pink,
                  width: 3.w,
                ),
              ),
              child: Center(
                child: Text(
                  number,
                  style: AppTypography.bodyMedium.copyWith(
                    color: _pink,
                    fontSize: 23.sp,
                    fontWeight: FontWeight.w500,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),

          // --------------------------------------------------------
          // TEXT
          // --------------------------------------------------------

          Positioned(
            left: 71.w,
            top: 0,
            right: 104.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),

                SizedBox(height: 10.h),

                Text(
                  description,
                  style: AppTypography.bodyMedium.copyWith(
                    color: const Color(0xffA8A8A8),
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.22,
                  ),
                ),
              ],
            ),
          ),

          // --------------------------------------------------------
          // IMAGE
          // --------------------------------------------------------

          Positioned(
            right: -2.w,
            top: -7.h,
            child: SizedBox(
              width: 100.w,
              height: 100.w,
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================================
// MILESTONE ROW
// ==================================================================

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.amount,
  });

  final String imagePath;
  final String title;
  final String subtitle;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70.h,
      child: Row(
        children: [
          // --------------------------------------------------------
          // IMAGE
          // --------------------------------------------------------

          SizedBox(
            width: 54.w,
            height: 54.w,
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
            ),
          ),

          SizedBox(width: 8.w),

          // --------------------------------------------------------
          // TEXT
          // --------------------------------------------------------

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),

                SizedBox(height: 8.h),

                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: const Color(0xffA8A8A8),
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),

          // --------------------------------------------------------
          // AMOUNT
          // --------------------------------------------------------

          ShaderMask(
            shaderCallback: (bounds) {
              return const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xff318CFF),
                  Color(0xffB044E5),
                ],
              ).createShader(bounds);
            },
            child: Text(
              amount,
              style: AppTypography.bodyMedium.copyWith(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}