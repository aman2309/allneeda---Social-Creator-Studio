import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ValidationText extends StatelessWidget {
  final String? error;

  const ValidationText({
    super.key,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    if (error == null || error!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(
        left: 6.w,
        top: 6.h,
      ),
      child: Text(
        error!,
        style: TextStyle(
          color: const Color(0xffFF4D4F),
          fontSize: 12.sp,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}