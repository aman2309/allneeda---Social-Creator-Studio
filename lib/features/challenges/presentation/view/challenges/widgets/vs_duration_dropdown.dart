
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../controller/challenge_controller.dart';

class VsDurationDropdown extends StatelessWidget {
  const VsDurationDropdown({
    super.key,
    required this.controller,
  });

  final ChallengeController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "Duration",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: " *",
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 18.sp,
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 10.h),

        Obx(
              () => DropdownButtonHideUnderline(
            child: DropdownButton2<String>(
              isExpanded: true,

              value: controller.selectedDuration.value.isEmpty
                  ? null
                  : controller.selectedDuration.value,

              hint: Text(
                "Select challenge duration",
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 16.sp,
                ),
              ),

              items: controller.durationItems.map((item) {
                return DropdownMenuItem<String>(
                  value: item["title"],
                  child: Text(
                    item["title"]!,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                    ),
                  ),
                );
              }).toList(),

              onChanged: (value) {
                if (value == null) return;

                final item = controller.durationItems.firstWhere(
                      (e) => e["title"] == value,
                );

                controller.selectDuration(item);
              },

              buttonStyleData: ButtonStyleData(
                height: 58.h,
                padding: EdgeInsets.symmetric(horizontal: 18.w),
                decoration: BoxDecoration(
                  color: const Color(0xff151515),
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(
                    color: const Color(0xff303030),
                  ),
                ),
              ),

              iconStyleData: const IconStyleData(
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.white,
                ),
              ),

              dropdownStyleData: DropdownStyleData(
                maxHeight: 260.h,

                decoration: BoxDecoration(
                  color: const Color(0xff151515),
                  borderRadius: BorderRadius.circular(18.r),
                ),

                offset: const Offset(0, 6),

                scrollbarTheme: ScrollbarThemeData(
                  thumbColor: WidgetStatePropertyAll(
                    Colors.grey.shade700,
                  ),
                ),
              ),

              menuItemStyleData: MenuItemStyleData(
                height: 58.h,
              ),
            ),
          ),
        ),
      ],
    );
  }
}