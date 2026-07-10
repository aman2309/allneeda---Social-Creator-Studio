import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PreviewVoteWidget extends StatelessWidget {
  const PreviewVoteWidget({
    super.key,
    required this.options,
    required this.question,
  });

  final List<String> options;
  final String question;


  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return const SizedBox();
    }

    return Positioned(
      left: 18.w,
      right: 78.w,
      bottom: 120.h,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            question,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8.h),


          Text(
            "Vote",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: 18.h),

          ...List.generate(
            options.length,
                (index) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: _VoteItem(
                title: options[index],
                percent: index == 0
                    ? 50
                    : (100 ~/ options.length),
                votes: index == 0
                    ? 56
                    : 23,
                selected: index == 0,
                color: index == 0
                    ? const Color(0xff4CD964)
                    : const Color(0xffFF3B30),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VoteItem extends StatelessWidget {
  const _VoteItem({
    required this.title,
    required this.percent,
    required this.votes,
    required this.selected,
    required this.color,
  });

  final String title;
  final int percent;
  final int votes;
  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        Container(
          width: 22.w,
          height: 22.w,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Icon(
            selected ? Icons.check : Icons.close,
            color: Colors.white,
            size: 15.sp,
          ),
        ),

        SizedBox(width: 12.w),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                children: [

                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  Text(
                    "$percent%",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10.h),

              ClipRRect(
                borderRadius: BorderRadius.circular(50),
                child: LinearProgressIndicator(
                  value: percent / 100,
                  minHeight: 5.h,
                  backgroundColor: Colors.white24,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),

              SizedBox(height: 6.h),

              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "$votes votes",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}