import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProgramHero extends StatelessWidget {
  final String title;
  final String description;
  final String image;

  const ProgramHero({
    super.key,
    required this.title,
    required this.description,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(image, width: 120.w, height: 120.w, fit: BoxFit.contain),

        SizedBox(height: 18.h),

        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 26.sp,
            fontWeight: FontWeight.w700,
            height: 1.1,
            letterSpacing: -0.5,
          ),
        ),

        SizedBox(height: 8.h),

        Text(
          description,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: const Color(0xFFD0D0D0),
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}
