import 'dart:io';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Compact emoji picker that stays inside the live screen instead of opening
/// another modal route.
class LiveInlineEmojiPicker extends StatelessWidget {
  const LiveInlineEmojiPicker({
    super.key,
    required this.controller,
    this.height,
  });

  final TextEditingController controller;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18.r),
      child: SizedBox(
        height: height ?? 245.h,
        child: EmojiPicker(
          textEditingController: controller,
          config: Config(
            height: height ?? 245.h,
            checkPlatformCompatibility: true,
            emojiViewConfig: EmojiViewConfig(
              backgroundColor: const Color(0xFF151515),
              columns: 7,
              emojiSizeMax: 28 * (Platform.isIOS ? 1.3 : 1),
            ),
            categoryViewConfig: const CategoryViewConfig(
              initCategory: Category.SMILEYS,
              backgroundColor: Color(0xFF151515),
              indicatorColor: Color(0xFFFF467E),
              iconColor: Color(0xFF9B9B9B),
              iconColorSelected: Color(0xFFFF467E),
              backspaceColor: Color(0xFFC2C2C2),
            ),
            bottomActionBarConfig: const BottomActionBarConfig(
              backgroundColor: Color(0xFF151515),
              buttonColor: Color(0xFF151515),
              buttonIconColor: Color(0xFFC2C2C2),
            ),
            searchViewConfig: const SearchViewConfig(
              backgroundColor: Color(0xFF151515),
              buttonIconColor: Color(0xFFC2C2C2),
            ),
          ),
        ),
      ),
    );
  }
}
