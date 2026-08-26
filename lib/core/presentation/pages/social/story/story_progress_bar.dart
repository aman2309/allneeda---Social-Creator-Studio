import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StoryProgressBar extends StatelessWidget {
  const StoryProgressBar({
    super.key,
    required this.isActive,
    required this.isCompleted,
    this.progress,
  });

  final bool isActive;
  final bool isCompleted;
  final AnimationController? progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2.r),
        color: Colors.white.withValues(alpha: 0.3),
      ),
      child: isCompleted
          ? Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2.r),
                color: Colors.white,
              ),
            )
          : isActive && progress != null
          ? AnimatedBuilder(
              animation: progress!,
              builder: (context, child) {
                return FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress!.value,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2.r),
                      color: Colors.white,
                    ),
                  ),
                );
              },
            )
          : null,
    );
  }
}
