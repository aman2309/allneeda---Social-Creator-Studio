import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'reward_bottom_sheet.dart';
import 'reward_card.dart';

class RewardSection extends StatelessWidget {
  final ChallengeController controller;
  final VoidCallback? onRewardChanged;

  const RewardSection({
    super.key,
    required this.controller,
    this.onRewardChanged
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              const Icon(
                Icons.card_giftcard,
                color: Colors.white,
                size: 20,
              ),

              SizedBox(width: 10.w),

              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "Reward",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const TextSpan(
                      text: " *",
                      style: TextStyle(
                        color: Colors.red,
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),

          if (!controller.hasReward.value)
            InkWell(
              borderRadius: BorderRadius.circular(18.r),
              onTap: () {

                RewardBottomSheet.show(
                  context,
                  titleController:
                  controller.rewardTitleController,
                  usageController:
                  controller.rewardUsageController,
                  onSave: () {

                    controller.saveReward(
                      title: controller
                          .rewardTitleController.text,
                      usage: controller
                          .rewardUsageController.text,
                    );
                    onRewardChanged?.call();
                  },
                );
              },
              child: Container(
                height: 72.h,
                decoration: BoxDecoration(
                  color: const Color(0xff111111),
                  borderRadius:
                  BorderRadius.circular(18.r),
                  border: Border.all(
                    color: Colors.white12,
                  ),
                ),
                child: Row(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [

                    Icon(
                      Icons.add,
                      color: Colors.white,
                      size: 26.sp,
                    ),

                    SizedBox(width: 10.w),

                    Text(
                      "Add reward",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          if (controller.hasReward.value)
            RewardCard(
              title: controller.rewardTitleController.text,
              usage: controller.rewardUsageController.text,

              onDelete: () {
                controller.removeReward();
              },

              onEdit: () {

                RewardBottomSheet.show(
                  context,
                  titleController:
                  controller.rewardTitleController,
                  usageController:
                  controller.rewardUsageController,
                  onSave: () {

                    controller.editReward(
                      title: controller
                          .rewardTitleController.text,
                      usage: controller
                          .rewardUsageController.text,
                    );
                    onRewardChanged?.call();
                  },
                );
              },
            ),
        ],
      );
    });
  }
}