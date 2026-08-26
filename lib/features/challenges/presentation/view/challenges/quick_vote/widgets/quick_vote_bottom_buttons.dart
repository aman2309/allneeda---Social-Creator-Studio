import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuickVoteBottomButtons extends StatelessWidget {
  const QuickVoteBottomButtons({
    super.key,
    required this.isDraftLoading,
    required this.isPostLoading,
    required this.onDraft,
    required this.onPost,
  });

  final bool isDraftLoading;
  final bool isPostLoading;
  final VoidCallback onDraft;
  final VoidCallback onPost;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52.h,
            child: OutlinedButton(
              onPressed: (isDraftLoading || isPostLoading) ? null : onDraft,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xff303030)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: isDraftLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      "Save draft",
                      style: TextStyle(color: Colors.white),
                    ),
            ),
          ),
        ),

        SizedBox(width: 14.w),

        Expanded(
          child: SizedBox(
            height: 52.h,
            child: InkWell(
              onTap: (isDraftLoading || isPostLoading) ? null : onPost,
              borderRadius: BorderRadius.circular(16.r),
              child: Ink(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xff28B8FF),
                      Color(0xffA848FF),
                      Color(0xffFF2D7A),
                    ],
                  ),
                ),
                child: Center(
                  child: isPostLoading
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "Post",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
