import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PartnerProgramsHeaderContent extends StatelessWidget {
  const PartnerProgramsHeaderContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top illustration
        Image.asset(
          'assets/images/allneeda_studio/program_banner.png',
          width: 244.w,
          height: 160.h,
          fit: BoxFit.contain,
        ),

        SizedBox(height: 4.h),

        // Title
        Text(
          'Work & Earn with\nAllneeda',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 28.sp,
            fontWeight: FontWeight.w700,
            height: 1.08,
            letterSpacing: -0.5,
          ),
        ),

        SizedBox(height: 14.h),

        // Description
        Text(
          'Join our programs, register your business,',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFFA5A5A5),
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
            // height: 1.35,
          ),
        ),
        Text(
          'collaborate with us, build your career, earn rewards',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFFA5A5A5),
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
            // height: 1.35,
          ),
        ),
        Text(
          'and grow with the Allneeda ecosystem.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFFA5A5A5),
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
            // height: 1.35,
          ),
        ),

        SizedBox(height: 20.h),

        // How it works
        Container(
          width: double.infinity,
          height: 52.h,
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFF303030), width: 1),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16.r),
              onTap: () {},
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'How it works',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.black,
                      size: 17.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
