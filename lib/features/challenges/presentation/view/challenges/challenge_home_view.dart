import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/manage/manage_challenge_screen.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/widgets/reward_challenges_section.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/widgets/trending_challenge_section.dart';

class ChallengeHomeView extends StatelessWidget {
  const ChallengeHomeView({
    super.key,
    this.onItemTap,
    required this.onClose,
  });

  final ValueChanged<ChallengeType>? onItemTap;
  final VoidCallback onClose;

  static const List<_ChallengeItemData> _items = [

    _ChallengeItemData(
      type: ChallengeType.quickVote,
      title: "Quick vote",
      image: "assets/images/social/challenge/quick_vote.webp",
      backgroundColor: Color(0xFF7115E2),
    ),

    _ChallengeItemData(
      type: ChallengeType.vsChallenge,
      title: "VS challenge",
      image: "assets/images/social/challenge/vs_challenge.webp",
      backgroundColor: Colors.white,
    ),

    _ChallengeItemData(
      type: ChallengeType.rating,
      title: "Rating",
      image: "assets/images/social/challenge/rating.webp",
      backgroundColor: Color(0xFFF6FAC2),
    ),

    _ChallengeItemData(
      type: ChallengeType.opinion,
      title: "Opinion",
      image: "assets/images/social/challenge/opinion.webp",
      backgroundColor: Colors.white,
    ),

    // _ChallengeItemData(
    //   type: ChallengeType.group,
    //   title: "Group",
    //   image: "assets/images/social/challenge/group.webp",
    //   backgroundColor: Color(0xFF7115E2),
    // ),

    _ChallengeItemData(
      type: ChallengeType.local,
      title: "Local",
      image: "assets/images/social/challenge/local.webp",
      backgroundColor: Colors.white,
    ),

    _ChallengeItemData(
      type: ChallengeType.business,
      title: "Business",
      image: "assets/images/social/challenge/business.webp",
      backgroundColor: Color(0xFFCFEEF2),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [

          _ChallengeHeader(
            onClose: onClose,
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Column(
                children: [
                  SizedBox(height: 12.h),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      const int crossAxisCount = 4;

                      const double horizontalPadding = 0;
                      final double spacing = 10.w;

                      final double itemWidth =
                          (constraints.maxWidth -
                              horizontalPadding -
                              ((crossAxisCount - 1) * spacing)) /
                              crossAxisCount;

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _items.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: spacing,
                          mainAxisSpacing: 0.8.h,
                          childAspectRatio: itemWidth / (itemWidth + 28.h),
                        ),
                        itemBuilder: (_, index) {
                          final item = _items[index];
                          return _ChallengeItem(
                            item: item,
                            itemSize: itemWidth,
                            onTap: () {
                              onItemTap?.call(item.type);
                            },
                          );
                        },
                      );
                    },
                  ),
                  SizedBox(height: 12.h),

                  _ManageChallengeCard(),

                  SizedBox(height: 20.h),

                  TrendingChallengesSection(
                    onTap: (item) {},
                  ),

                  SizedBox(height: 20.h),

                  RewardChallengesSection(
                    onTap: (item) {},
                  ),

                  SizedBox(height: 28.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}



class _ChallengeItemData {
  final ChallengeType type;
  final String title;
  final String image;
  final Color backgroundColor;

  const _ChallengeItemData({
    required this.type,
    required this.title,
    required this.image,
    required this.backgroundColor,
  });
}

class _ChallengeItem extends StatelessWidget {
  final _ChallengeItemData item;
  final VoidCallback onTap;
  final double itemSize;

  const _ChallengeItem({
    required this.item,
    required this.onTap,
    required this.itemSize,
  });

  @override
  Widget build(BuildContext context) {
    final double circleSize = itemSize.clamp(56.0, 72.0);
    final double imageSize = circleSize * .55;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: circleSize,
            height: circleSize,
            decoration: BoxDecoration(
              color: item.backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.asset(
                item.image,
                width: imageSize,
                height: imageSize,
                fit: BoxFit.contain,
              ),
            ),
          ),

          SizedBox(height: 8.h),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            child: Text(
              item.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 11.sp.clamp(10.0, 12.0),
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _ChallengeHeader extends StatelessWidget {
  const _ChallengeHeader({
    super.key,
    required this.onClose,
  });

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 55.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(
        color: Color(0xff111111),
        border: Border(
          bottom: BorderSide(
            color: Color(0xff2B2B2B),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(100),
            onTap: onClose,
            child: SizedBox(
              width: 42.w,
              height: 42.w,
              child: Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
                size: 20.sp,
              ),
            ),
          ),

          Expanded(
            child: Center(
              child: Text(
                "Challenges",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          SizedBox(width: 42.w),
        ],
      ),
    );
  }
}
class _ManageChallengeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => ManageChallengeScreen(),));
      },
      child: Container(
        height: 50.h,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          color: const Color(0xff171717),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: const Color(0xff333333),
          ),
        ),

        child: Row(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                color: Colors.transparent,
              ),
              child: const Icon(
                Icons.assignment_outlined,
                color: Colors.white,
              ),
            ),

            SizedBox(width: 5.w),

            Expanded(

              child: Text(
                "Manage your challenges",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Icon(
              Icons.arrow_forward,
              color: Colors.white,
              size: 24.sp,
            ),
          ],
        ),
      ),
    );
  }
}