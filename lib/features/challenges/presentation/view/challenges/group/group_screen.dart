import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';

import '../widgets/create_group_bottom_sheet.dart';


class GroupScreen extends StatelessWidget {
  GroupScreen({super.key});

  final ChallengeController controller =
  Get.put(ChallengeController());


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff000000),
      appBar: AppBar(
        backgroundColor: const Color(0xff151515),
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          "Group challenge",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            width: 42.w,
            height: 42.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white10,
              ),
            ),
            child: const Icon(
              Icons.close,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                /// IMAGE
                Image.asset(
                  "assets/images/social/challenge/group.png",
                  width: 95.w,
                  height: 95.w,
                ),

                SizedBox(height: 24.h),

                Text(
                  "Welcome to\ngroup challenge",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w600,
                    height: 1,
                    letterSpacing: 0,
                  ),
                ),

                SizedBox(height: 16.h),


                Text(
                  "Create a group to post & participate on challenges.",
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: TextStyle(
                    color: const Color(0xFF8F8F8F),
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w300,
                    height: 1,
                    // letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 28.h),

                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.r),
                      gradient: const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xFF299FF1),
                          Color(0xFFB33BC2),
                          Color(0xFFF9246B),
                        ],
                      ),
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          builder: (_) => const CreateGroupBottomSheet(),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.only(
                          left: 20.w,
                          right: 16.w,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 22.sp,
                          ),
                          SizedBox(width: 10.w),
                          Text(
                            "Create group",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}