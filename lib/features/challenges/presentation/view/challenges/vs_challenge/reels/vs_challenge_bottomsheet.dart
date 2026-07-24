import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';

import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel_challenge_model.dart';

class VsChallengeBottomSheet extends StatefulWidget {
  const VsChallengeBottomSheet({
    super.key,
    required this.item1,
    required this.item2,
    required this.onSubmit,
  });

  final ReelVsItem item1;
  final ReelVsItem item2;

  final Future<bool> Function(int index) onSubmit;

  @override
  State<VsChallengeBottomSheet> createState() =>
      _VsChallengeBottomSheetState();
}

class _VsChallengeBottomSheetState
    extends State<VsChallengeBottomSheet> {

  int? selectedIndex;

  bool isSubmitting = false;

  String message = "";
  @override

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(32.r),
          ),
        ),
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
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 26.sp,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 12.h),

            Divider(
              color: Colors.white10,
              height: 1,
            ),

            SizedBox(height: 28.h),

            Text(
              "Which one you like ?",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 34.h),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                _buildItem(widget.item1, 0),

                SizedBox(width: 45.w),

                _buildItem(widget.item2, 1),
              ],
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
                    color: message.toLowerCase().contains("recorded")
                        ? Colors.green
                        : Colors.orange,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            SizedBox(height: 35.h),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(
      ReelVsItem item,
      int index,
      ) {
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
          const Duration(milliseconds: 500),
        );

        final success = await widget.onSubmit(index);

        if (!mounted) return;


        final ChallengeController controller =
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            padding: EdgeInsets.all(selected ? 4.w : 0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? Colors.white
                    : Colors.transparent,
                width: 3,
              ),
            ),
            child: AnimatedScale(
              duration: const Duration(milliseconds: 250),
              scale: selected ? 1.08 : 1,
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: item.image,
                  width: 60.w,
                  height: 60.w,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    width: 60.w,
                    height: 60.w,
                    color: Colors.grey.shade800,
                    child: const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    width: 90.w,
                    height: 90.w,
                    color: Colors.grey.shade800,
                    child: const Icon(
                      Icons.image,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 12.h),


          SizedBox(
            width: 100.w,
            child: Text(
              item.title,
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
    );
  }
}