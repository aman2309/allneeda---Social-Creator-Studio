import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/features/social_reels/domain/entities/reel_challenge_model.dart';

class QuickVoteBottomSheet extends StatefulWidget {
  const QuickVoteBottomSheet({
    super.key,
    required this.question,
    required this.options,
    required this.onSubmit,
  });

  final String question;
  final List<ReelVoteOption> options;

  final Function(int index) onSubmit;

  @override
  State<QuickVoteBottomSheet> createState() =>
      _QuickVoteBottomSheetState();
}

class _QuickVoteBottomSheetState
    extends State<QuickVoteBottomSheet> {


  int? selectedIndex;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xff0D0D0D),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28.r),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(0.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            Container(
              width: 45.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: Colors.grey.shade500,
                borderRadius: BorderRadius.circular(20),
              ),
            ),

            SizedBox(height: 22.h),

            Text(
              widget.question,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 25.h),

            Wrap(
              alignment: WrapAlignment.center,
              spacing: 30.w,
              runSpacing: 20.h,
              children: List.generate(widget.options.length, (index) {
                final option = widget.options[index];
                final selected = selectedIndex == index;

                return GestureDetector(
                  onTap: _isSubmitting
                      ? null
                      : () async {
                    setState(() {
                      selectedIndex = index;
                      _isSubmitting = true;
                    });

                    await Future.delayed(
                      const Duration(milliseconds: 220),
                    );

                    widget.onSubmit(index);
                  },
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 250),
                    scale: selected ? 1.08 : 1,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 120.w,
                      padding: EdgeInsets.symmetric(
                        vertical: 14.h,
                        horizontal: 10.w,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.white.withOpacity(.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(
                          color: selected
                              ? Colors.white
                              : Colors.white.withOpacity(.12),
                          width: selected ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        children: [

                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 74.w,
                            height: 74.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? Colors.white
                                    : Colors.transparent,
                                width: 3,
                              ),
                              boxShadow: selected
                                  ? [
                                BoxShadow(
                                  color: Colors.white.withOpacity(.20),
                                  blurRadius: 18,
                                )
                              ]
                                  : [],
                            ),
                            child: ClipOval(
                              child: Container(
                                color: Colors.white12,
                                child: Icon(
                                  Icons.how_to_vote_rounded,
                                  color: Colors.white70,
                                  size: 32.sp,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: 12.h),

                          Text(
                            option.text ?? "",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 18.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),

            SizedBox(height: 15.h),
          ],
        ),
      ),
    );
  }
}