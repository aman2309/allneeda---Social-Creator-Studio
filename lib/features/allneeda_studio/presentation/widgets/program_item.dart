import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProgramItem extends StatelessWidget {
  final String text;

  const ProgramItem({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 18.w,
          height: 18.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF20C94F), width: 1.2),
          ),
          child: Icon(Icons.check, color: const Color(0xFF20C94F), size: 12.sp),
        ),

        SizedBox(width: 8.w),

        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: const Color(0xFFE5E5E5),
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              height: 1.25,
            ),
          ),
        ),
      ],
    );
  }
}
