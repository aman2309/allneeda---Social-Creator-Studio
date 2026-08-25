import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BackButtonHeader extends StatelessWidget {
  final VoidCallback onTap;

  const BackButtonHeader({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: EdgeInsets.all(8.w),
          child: Icon(
            Icons.arrow_back_rounded,
            color: Colors.white,
            size: 27.sp,
          ),
        ),
      ),
    );
  }
}
