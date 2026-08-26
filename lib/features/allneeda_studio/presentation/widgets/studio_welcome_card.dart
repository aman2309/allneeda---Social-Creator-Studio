import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StudioWelcomeCard extends StatelessWidget {
  const StudioWelcomeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 160.h,
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFF383838), width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Welcome back creator',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),

          SizedBox(height: 6.h),

          Text(
            'Create, edit and grow with Allneeda studio.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF9B9B9B),
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              height: 1.2,
            ),
          ),

          SizedBox(height: 18.h),

          SizedBox(
            height: 38.h,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: Icon(Icons.add, color: Colors.white, size: 20.sp),
              label: Text(
                'New project',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF2777),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
