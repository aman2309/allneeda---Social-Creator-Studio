import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/validation/validation_text.dart';

class CaptionSection extends StatelessWidget {
  const CaptionSection({
    super.key,
    required this.captionController,
    required this.hashtagController,
    this.onCaptionChanged,
    this.onHashtagChanged,
    this.captionError,
  });

  final TextEditingController captionController;
  final TextEditingController hashtagController;
  final VoidCallback? onCaptionChanged;
  final VoidCallback? onHashtagChanged;
  final String? captionError;

  InputDecoration _decoration({
    required String hint,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xff7A7A7A),
      ),
      filled: true,
      fillColor: const Color(0xff141414),
      suffixIcon: suffix,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: 16.h,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: const BorderSide(
          color: Color(0xff2C2C2C),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: const BorderSide(
          color: Colors.white24,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [


        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "Caption",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),

              TextSpan(
                text: " *",
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 16.sp,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),

        TextField(
          controller: captionController,
          onChanged: (_) {
            onCaptionChanged?.call();
          },
          style: const TextStyle(color: Colors.white),
          decoration: _decoration(
            hint: "Enter your caption",
          ),
        ),
        ValidationText(
          error: captionError,
        ),

        SizedBox(height: 22.h),

        Text(
          "Add hashtag",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 10.h),

        TextField(
          controller: hashtagController,
          onChanged: (_) {
            onCaptionChanged?.call();
          },
          style: const TextStyle(color: Colors.white),
          decoration: _decoration(
            hint: "Enter hashtag",
            suffix: Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: Center(
                widthFactor: 1,
                child: Text(
                  "#",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w500,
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