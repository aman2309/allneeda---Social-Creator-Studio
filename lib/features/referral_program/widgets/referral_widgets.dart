import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';


class ReferralHeroSection extends StatelessWidget {
  const ReferralHeroSection({
    super.key,
    required this.rewardAmount,
  });

  final int rewardAmount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 190.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // ============================================================
          // TEXT CONTENT
          // ============================================================
          Positioned(
            left: 0,
            top: 0,
            child: SizedBox(
              width: 235.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Invite friends &',
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 20.sp,
                      height: 1.20,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.35,
                    ),
                  ),

                  Text(
                    'get referral points.',
                    maxLines: 1,
                    overflow: TextOverflow.visible,
                    style: AppTypography.bodyMedium.copyWith(
                      color: Colors.white,
                      fontSize: 20.sp,
                      height: 1.20,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.35,
                    ),
                  ),

                  SizedBox(height: 11.h),

                  // ====================================================
                  // REWARD
                  // ====================================================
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
                      '\$$rewardAmount',
                      style: AppTypography.bodyMedium.copyWith(
                        color: Colors.white,
                        fontSize: 44.sp,
                        height: 0.98,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -1.5,
                      ),
                    ),
                  ),

                  SizedBox(height: 11.h),

                  Text(
                    'You get \$$rewardAmount, your friend\n'
                        'gets \$10 when they join\n'
                        'Allneeda.',
                    style: AppTypography.bodyMedium.copyWith(
                      color: const Color(0xffA8A8A8),
                      fontSize: 15.sp,
                      height: 1.30,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.15,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ============================================================
          // GIFT IMAGE
          // ============================================================
          Positioned(
            right: -2.w,
            top: 8.h,
            child: SizedBox(
              width: 175.w,
              height: 175.h,
              child: Image.asset(
                'assets/images/social/gift.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class ReferralEarnedCard extends StatelessWidget {
  const ReferralEarnedCard({
    super.key,
    required this.amount,
    required this.currency,
  });

  final double amount;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 70.h,
      padding: EdgeInsets.symmetric(
        horizontal: 16.w,
      ),
      decoration: BoxDecoration(
        color: const Color(0xff111111),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xff303030),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // ----------------------------------------------------------
          // Wallet icon box
          // ----------------------------------------------------------
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(18.r),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: Colors.white,
              size: 24.w,
            ),
          ),

          SizedBox(width: 14.w),

          // ----------------------------------------------------------
          // Earned amount
          // ----------------------------------------------------------
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your earned',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: const Color(0xffA8A8A8),
                    fontSize: 14.sp,
                    height: 1.1,
                    fontWeight: FontWeight.w400,
                  ),
                ),

                SizedBox(height: 4.h),

                Text(
                  _formatMoney(amount, currency),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                    fontSize: 20.sp,
                    height: 1.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // ----------------------------------------------------------
          // Arrow
          // ----------------------------------------------------------
          SizedBox(
            width: 24.w,
            height: 64.h,
            child: Center(
              child: Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
                size: 28.w,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReferralStatsCard extends StatelessWidget {
  const ReferralStatsCard({
    super.key,
    required this.friendsJoined,
    required this.totalEarned,
    required this.availableBalance,
    required this.currency,
  });

  final int friendsJoined;
  final double totalEarned;
  final double availableBalance;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 100.h,
      padding: EdgeInsets.symmetric(
        horizontal: 4.w,
        vertical: 10.h,
      ),
      decoration: BoxDecoration(
        color: const Color(0xff111111),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xff303030),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ReferralStatItem(
              imagePath: 'assets/icons/social/user.png',
              value: friendsJoined.toString(),
              label: 'Friends joined',
            ),
          ),

          _VerticalDivider(),

          Expanded(
            child: _ReferralStatItem(
              imagePath: 'assets/icons/social/dollar_circle.png',
              value: _formatMoney(
                totalEarned,
                currency,
              ),
              label: 'Total earned',
            ),
          ),

          _VerticalDivider(),

          Expanded(
            child: _ReferralStatItem(
              imagePath: 'assets/icons/social/card.png',
              value: _formatMoney(
                availableBalance,
                currency,
              ),
              label: 'Available balance',
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferralStatItem extends StatelessWidget {
  const _ReferralStatItem({
    required this.imagePath,
    required this.value,
    required this.label,
  });

  final String imagePath;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 28.w,
          height: 28.w,
          child: Image.asset(
            imagePath,
            fit: BoxFit.contain,
          ),
        ),

        SizedBox(height: 6.h),

        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontSize: 16.sp,
            height: 1.0,
            fontWeight: FontWeight.w700,
          ),
        ),

        SizedBox(height: 7.h),

        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium.copyWith(
            color: const Color(0xffA8A8A8),
            fontSize: 12.sp,
            height: 1.0,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 60.h,
      color: const Color(0xff2E2E2E),
    );
  }
}

class ReferralLinkField extends StatelessWidget {
  const ReferralLinkField({
    super.key,
    required this.link,
    required this.onCopy,
  });

  final String link;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52.h,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 52.h,
              padding: EdgeInsets.symmetric(
                horizontal: 18.w,
              ),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: const Color(0xff111111),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16.r),
                  bottomLeft: Radius.circular(16.r),
                ),
                border: Border.all(
                  color: const Color(0xff303030),
                  width: 1,
                ),
              ),
              child: Text(
                link.isEmpty
                    ? 'Referral link unavailable'
                    : link,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyMedium.copyWith(
                  color: link.isEmpty
                      ? const Color(0xff777777)
                      : const Color(0xffE4E4E4),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),

          SizedBox(width: 6.w),

          GestureDetector(
            onTap: onCopy,
            child: Container(
              width: 64.w,
              height: 64.h,
              decoration: BoxDecoration(
                color: const Color(0xff111111),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(16.r),
                  bottomRight: Radius.circular(16.r),
                ),
                border: Border.all(
                  color: const Color(0xff303030),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.content_copy_outlined,
                color: Colors.white,
                size: 22.w,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReferralInviteButton extends StatelessWidget {
  const ReferralInviteButton({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xff349BFF),
              Color(0xffA53EDC),
              Color(0xffff1d73),
            ],
          ),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Text(
          'Invite friends',
          style: AppTypography.bodyMedium.copyWith(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class ReferralInfoCard extends StatelessWidget {
  const ReferralInfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor = Colors.white,
    this.useEmojiIcon = false,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool useEmojiIcon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: double.infinity,
        height: 92.h,
        padding: EdgeInsets.symmetric(
          horizontal: 20.w,
        ),
        decoration: BoxDecoration(
          color: const Color(0xff111111),
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: Row(
          children: [
            // --------------------------------------------------------
            // ICON
            // --------------------------------------------------------
            if (useEmojiIcon)
              SizedBox(
                width: 69.w,
                height: 69.w,
                child: Image.asset(
                  'assets/images/social/victory_cup.png',
                  fit: BoxFit.contain,
                ),
              )
            else
              Container(
                width: 69.w,
                height: 69.w,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(19.r),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20.w,
                ),
              ),

            SizedBox(width: useEmojiIcon ? 8.w : 16.w),

            // --------------------------------------------------------
            // TITLE + SUBTITLE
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
                      fontSize: 16.sp,
                      height: 1.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  SizedBox(height: 7.h),

                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyMedium.copyWith(
                      color: const Color(0xff9B9B9B),
                      fontSize: 13.sp,
                      height: 1.0,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            // --------------------------------------------------------
            // ARROW
            // --------------------------------------------------------
            SizedBox(
              width: 28.w,
              child: Center(
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white,
                  size: 29.w,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
String _formatMoney(
    double amount,
    String currency,
    ) {
  final symbol = currency.toUpperCase() == 'USD'
      ? '\$'
      : currency;

  return '$symbol${amount.toStringAsFixed(2)}';
}