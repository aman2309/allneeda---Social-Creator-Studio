import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';

import '../../../core/constants/app_assets.dart';

class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback onClear;
  final VoidCallback onBack;

  const SearchBarWidget({
    super.key,
    required this.controller,
    required this.onChanged,
    this.onSubmitted,
    required this.onClear,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onBack,
          child: Container(
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              color: Colors.black,
              // shape: BoxShape.circle,
              borderRadius: BorderRadius.circular(16.r),

              border: Border.all(color: Colors.white10),
            ),
            child: Icon(Icons.arrow_back, size: 22.w, color: Colors.white),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Container(
            height: 52.h,
            decoration: BoxDecoration(
              color: AppColors.borderDark1,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: Colors.white10),
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: GoogleFonts.sora(color: Colors.white, fontSize: 14.sp),
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: GoogleFonts.sora(
                  color: Colors.white54,
                  fontSize: 16.sp,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 14.h,
                ),
                suffixIcon: controller.text.isNotEmpty
                    ? GestureDetector(
                        onTap: onClear,
                        child: Icon(
                          Icons.close,
                          size: 20.w,
                          color: Colors.white54,
                        ),
                      )
                    // Padding shrinks the area inside the decorator's
                    // mandatory 48x48 suffix slot so the asset renders small.
                    : Padding(
                        padding: EdgeInsets.all(15.w),
                        child: Image.asset(
                          AppAssets.inboxSearch,
                          width: 18.w,
                          height: 18.w,
                          fit: BoxFit.contain,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
