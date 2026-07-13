import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class RewardChallengesSection extends StatelessWidget {
  const RewardChallengesSection({
    super.key,
    required this.onTap,
  });

  final ValueChanged<RewardChallengeModel> onTap;

  static final List<RewardChallengeModel> _items = [

    RewardChallengeModel(
      title: "Vote & win \$5",
      subtitle: "Top 100 voters will get \$5 reward.",
      users: "223k users",
      icon: "assets/images/social/challenge/gift.png",
      gradient: const [
        Color(0xff2DA8FF),
        Color(0xff6B45F5),
        Color(0xffF52F87),
      ],
    ),

    RewardChallengeModel(
      title: "Vote & win \$10",
      subtitle: "Get Extra Reward",
      users: "223k users",
      icon: "assets/images/social/challenge/gift.png",
      gradient: const [
        Color(0xff44A300),
        Color(0xff375DFF),
      ],
    ),

  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Text(
          "Reward Challenges",
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),

        SizedBox(height: 14.h),

        SizedBox(
          height: 118.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _items.length,
            separatorBuilder: (_, __) => SizedBox(width: 12.w),
            itemBuilder: (_, index) {
              final item = _items[index];
              return RewardChallengeCard(
                item: item,
                onTap: () => onTap(item),
              );
            },
          ),
        ),

      ],
    );
  }
}

class RewardChallengeModel {

  final String title;
  final String subtitle;
  final String users;
  final String icon;
  final List<Color> gradient;

  RewardChallengeModel({
    required this.title,
    required this.subtitle,
    required this.users,
    required this.icon,
    required this.gradient,
  });

}

class RewardChallengeCard extends StatelessWidget {

  final RewardChallengeModel item;
  final VoidCallback onTap;

  const RewardChallengeCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 258.w,
        padding: EdgeInsets.symmetric(
          horizontal: 18.w,
          vertical: 12.h,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: item.gradient,
          ),

        ),

        child: Row(
          children: [
            Image.asset(
              item.icon,
              width: 42.w,
              height: 42.w,
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.title,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    item.subtitle,
                    maxLines: 2,
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(.92),
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 14.sp,
                        color: Colors.white70,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        item.users,
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}