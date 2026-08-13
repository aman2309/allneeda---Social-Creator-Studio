import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel_challenge_model.dart';

class QuickVoteBottomSheet extends StatefulWidget {
  const QuickVoteBottomSheet({
    super.key,
    required this.question,
    required this.options,
    required this.onSubmit,
  });

  final String question;
  final List<ReelVoteOption> options;

  final Future<bool> Function(int index) onSubmit;
  @override
  State<QuickVoteBottomSheet> createState() => _QuickVoteBottomSheetState();
}

class _QuickVoteBottomSheetState extends State<QuickVoteBottomSheet> {
  int? selectedIndex;
  bool isSubmitting = false;
  String message = "";

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xff0D0D0D),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      child: Padding(
        padding: EdgeInsets.all(0.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 10.h),

            Container(
              width: 60.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: Colors.grey.shade700,
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),

            SizedBox(height: 18.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: Row(
                children: [
                  Text(
                    "Vote",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close, color: Colors.white, size: 26.sp),
                  ),
                ],
              ),
            ),

            SizedBox(height: 12.h),

            const Divider(color: Colors.white10, height: 1),

            SizedBox(height: 28.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Text(
                widget.question,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            SizedBox(height: 25.h),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 30.w,
              runSpacing: 20.h,
              children: List.generate(widget.options.length, (index) {
                final option = widget.options[index];
                final selected = selectedIndex == index;

                return GestureDetector(
                  onTap: isSubmitting
                      ? null
                      : () async {
                          setState(() {
                            selectedIndex = index;
                            isSubmitting = true;
                            message = "";
                          });

                          await Future.delayed(
                            const Duration(milliseconds: 350),
                          );

                          final success = await widget.onSubmit(index);

                          if (!mounted) return;

                          final controller =
                              Get.isRegistered<ChallengeController>()
                              ? Get.find<ChallengeController>()
                              : Get.put(ChallengeController());

                          if (success) {
                            setState(() {
                              message = controller.voteMessage.value;
                            });

                            await Future.delayed(
                              const Duration(milliseconds: 700),
                            );

                            if (mounted) {
                              Navigator.pop(context, true);
                            }
                          } else {
                            setState(() {
                              selectedIndex = null;
                              isSubmitting = false;
                              message = controller.voteMessage.value;
                            });
                          }
                        },
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 250),
                    scale: selected ? 1.08 : 1,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: MediaQuery.of(context).size.width * 0.38,

                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 60.w,
                            height: 60.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? Colors.white
                                    : Colors.transparent,
                                width: 3,
                              ),
                              boxShadow: selected
                                  ? [
                                      BoxShadow(
                                        color: Colors.white.withValues(
                                          alpha: .20,
                                        ),
                                        blurRadius: 18,
                                      ),
                                    ]
                                  : [],
                            ),
                            child: ClipOval(
                              child: Container(
                                color: Colors.white12,
                                child: Container(
                                  width: 58.w,
                                  height: 58.w,
                                  decoration: BoxDecoration(
                                    color: option.text.toLowerCase() == "yes"
                                        ? Colors.green.withValues(alpha: .15)
                                        : option.text.toLowerCase() == "no"
                                        ? Colors.red.withValues(alpha: .15)
                                        : Colors.white12,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    option.text.toLowerCase() == "yes"
                                        ? Icons.check
                                        : option.text.toLowerCase() == "no"
                                        ? Icons.close
                                        : Icons.how_to_vote_rounded,
                                    color: option.text.toLowerCase() == "yes"
                                        ? Colors.green
                                        : option.text.toLowerCase() == "no"
                                        ? Colors.red
                                        : Colors.white70,
                                    size: 28.sp,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: 12.h),

                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              option.text,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15.sp,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),

            SizedBox(height: 20.h),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: message.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      key: ValueKey(message),
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: message.toLowerCase().contains("submitted")
                              ? Colors.green
                              : Colors.orange,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ),

            SizedBox(height: 30.h),

            SizedBox(height: 15.h),
          ],
        ),
      ),
    );
  }
}
