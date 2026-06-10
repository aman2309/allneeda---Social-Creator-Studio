import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';

class EmojiPickerWidget extends StatelessWidget {
  const EmojiPickerWidget({
    super.key,
    required this.onEmojiSelected,
    required this.onSoundToggle,
    this.isSoundEnabled = true,
  });

  final Function(String emoji) onEmojiSelected;
  final VoidCallback onSoundToggle;
  final bool isSoundEnabled;

  // Emoji list based on Figma design
  static const List<String> emojis = [
    '🤗',
    '👍',
    '❤️',
    '😅',
    '😌',
    '😵',
    '🤭',
    '🙄',
    '🤕',
    '🤢',
    '🤮',
    '🤧',
    '🥵',
    '🥶',
    '🤨',
    '😵',
    '😵',
    '😵‍💫',
    '😤',
    '🤠',
    '🥳',
    '🥸',
    '😎',
    '😮',
    '🤓',
    '🧐',
    '😞',
    '😐',
    '🙁',
    '😢',
    '😟',
    '😔',
    '😲',
    '😲',
    '😲',
    '😮',
    '🥺',
    '😭',
    '😭',
    '😱',
    '🙁',
    '😰',
    '😰',
    '😢',
    '😢',
    '🥹',
    '🥹',
    '😱',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1.sw,
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 36.h),
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Emoji Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
              crossAxisSpacing: 8.w,
              mainAxisSpacing: 8.h,
              childAspectRatio: 1.0,
            ),
            itemCount: emojis.length,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => onEmojiSelected(emojis[index]),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Center(
                    child: Text(
                      emojis[index],
                      style: TextStyle(fontSize: 24.sp),
                    ),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 20.h),
          // Sound Toggle
          GestureDetector(
            onTap: onSoundToggle,
            child: Text(
              'Sound',
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 18.sp,
                color: Colors.white,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          SizedBox(height: 10.h),
          // Clapping Hands
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('👏', style: TextStyle(fontSize: 24.sp)),
              SizedBox(width: 8.w),
              Text('👏', style: TextStyle(fontSize: 24.sp)),
            ],
          ),
        ],
      ),
    );
  }
}
