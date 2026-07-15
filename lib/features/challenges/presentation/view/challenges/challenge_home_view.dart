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
      image: "assets/images/social/challenge/quick_vote.png",
      backgroundColor: Color(0xFF7115E2),
    ),

    _ChallengeItemData(
      type: ChallengeType.vsChallenge,
      title: "VS challenge",
      image: "assets/images/social/challenge/vs_challenge.png",
      backgroundColor: Colors.white,
    ),

    _ChallengeItemData(
      type: ChallengeType.rating,
      title: "Rating",
      image: "assets/images/social/challenge/rating.png",
      backgroundColor: Color(0xFFF6FAC2),
    ),

    _ChallengeItemData(
      type: ChallengeType.opinion,
      title: "Opinion",
      image: "assets/images/social/challenge/opinion.png",
      backgroundColor: Colors.white,
    ),

    // _ChallengeItemData(
    //   type: ChallengeType.group,
    //   title: "Group",
    //   image: "assets/images/social/challenge/group.png",
    //   backgroundColor: Color(0xFF7115E2),
    // ),

    _ChallengeItemData(
      type: ChallengeType.local,
      title: "Local",
      image: "assets/images/social/challenge/local.png",
      backgroundColor: Colors.white,
    ),

    _ChallengeItemData(
      type: ChallengeType.business,
      title: "Business",
      image: "assets/images/social/challenge/business.png",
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

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),

                    itemCount: _items.length,
                    gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 1.h,
                      crossAxisSpacing: 10.w,
                      childAspectRatio: .70,
                    ),
                    itemBuilder: (_, index) {
                      final item = _items[index];

                      return _ChallengeItem(
                        item: item,
                        onTap: () {
                          onItemTap?.call(item.type);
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

  const _ChallengeItem({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72.w,
            height: 72.w,
            decoration: BoxDecoration(
              color: item.backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.asset(
                item.image,
                width: 40.w,
                height: 40.w,
                fit: BoxFit.contain,
              ),
            ),
          ),

          SizedBox(height: 8.h),

          SizedBox(
            height: 34.h,
            child: Text(
              item.title,
              textAlign: TextAlign.center,
              // maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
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