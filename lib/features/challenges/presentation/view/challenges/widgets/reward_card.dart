import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RewardCard extends StatelessWidget {
  final String title;
  final String usage;

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const RewardCard({
    super.key,
    required this.title,
    required this.usage,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12,vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xff171717),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: Colors.white10,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Container(
            width: 38.w,
            height: 48.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.04),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.card_giftcard,
              color: Colors.white,
              size: 22.sp,
            ),
          ),

          SizedBox(width: 4.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 2.h),

                Text(
                  usage,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13.sp,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 10.w),

          Row(
            children: [

              InkWell(
                onTap: onEdit,
                child: Icon(
                  Icons.edit_outlined,
                  color: Colors.white,
                  size: 25.sp,
                ),
              ),

              SizedBox(width: 12.h),

              InkWell(
                onTap: onDelete,
                child: Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 25.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}