import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class StudioProfilePopup extends StatelessWidget {
  const StudioProfilePopup({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: () {
          context.pop();
        },
        child: Container(
          width: 234.w,
          height: 40.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: const Color(0xFF111111),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFF353535), width: 1),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(Icons.arrow_back, color: Colors.white, size: 19.sp),

              SizedBox(width: 14.w),

              ClipOval(
                child: Image.asset(
                  'assets/images/allneeda_studio/profile.png',
                  width: 34.w,
                  height: 34.w,
                  fit: BoxFit.cover,
                ),
              ),

              SizedBox(width: 10.w),

              Text(
                'Back to Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
