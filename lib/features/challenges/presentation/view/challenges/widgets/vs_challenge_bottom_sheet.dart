import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/challenges/models/vs_challenge_args.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';

Future<VsChallengeArgs?> showVsChallengeBottomSheet(
    BuildContext context,
    ) {
  return showModalBottomSheet<VsChallengeArgs>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xff121212),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(30),
      ),
    ),
    builder: (_) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 18.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Drag Handle
              Container(
                width: 52.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: const Color(0xff4B4B4B),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),

              SizedBox(height: 24.h),

              /// Header
              Row(
                children: [
                  Text(
                    "VS challenge",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(100),
                    child: Padding(
                      padding: EdgeInsets.all(4.w),
                      child: Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24.sp,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 24.h),

              _item(
                context,
                emoji: "🍔",
                title: "Food battle",
                value: const VsChallengeArgs(
                  title: "Food battle",
                  challengeType: ChallengeType.vsChallenge,
                  category: VsChallengeCategory.foodBattle,
                ),
              ),

              SizedBox(height: 12.h),

              _item(
                context,
                emoji: "👚",
                title: "Fashion face off",
                value: const VsChallengeArgs(
                  title: "Fashion face off",
                  challengeType: ChallengeType.vsChallenge,
                  category: VsChallengeCategory.fashionFaceOff,
                ),
              ),

              SizedBox(height: 16.h),

              InkWell(
                borderRadius: BorderRadius.circular(18.r),
                onTap: () {
                  Navigator.pop(
                    context,
                    const VsChallengeArgs(
                      title: "Custom",
                      challengeType: ChallengeType.vsChallenge,
                      category: VsChallengeCategory.custom,
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: 65.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18.r),
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xff3FA9F5),
                        Color(0xff8E44F8),
                        Color(0xffFF2D7A),
                      ],
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        "assets/images/social/challenge/vs_challenge.png",
                        width: 28.w,
                        height: 28.w,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        "Create custom VS",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 8.h),
            ],
          ),
        ),
      );
    },
  );
}

Widget _item(
    BuildContext context, {
      required String emoji,
      required String title,
      required VsChallengeArgs value,
    }) {
  return InkWell(
    borderRadius: BorderRadius.circular(18.r),
    onTap: () {
      Navigator.pop(context, value);
    },
    child: Container(
      height: 65.h,
      decoration: BoxDecoration(
        color: const Color(0xff1A1A1A),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: const Color(0xff343434),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            emoji,
            style: TextStyle(fontSize: 30.sp),
          ),
          SizedBox(width: 14.w),
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}