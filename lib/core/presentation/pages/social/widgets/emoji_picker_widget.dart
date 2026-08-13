import 'dart:io';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmojiPickerWidget extends StatefulWidget {
  const EmojiPickerWidget({
    super.key,
    required this.onEmojiSelected,
    required this.onSoundToggle,
    this.isSoundEnabled = true,
  });

  final Function(String emoji) onEmojiSelected;
  final VoidCallback onSoundToggle;
  final bool isSoundEnabled;

  @override
  State<EmojiPickerWidget> createState() => _EmojiPickerWidgetState();
}

class _EmojiPickerWidgetState extends State<EmojiPickerWidget> {
  bool _isPickerReady = false;

  @override
  void initState() {
    super.initState();
    // Delay loading the picker until the bottom sheet animation finishes
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) {
        setState(() {
          _isPickerReady = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        if (didPop) return;
      },
      child: Container(
        height: 400.h,
        decoration: BoxDecoration(
          color: const Color(0xFF111111),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
          ),
        ),
        child: Column(
          children: [
            // Drag Handle
            Container(
              margin: EdgeInsets.only(top: 12.h, bottom: 4.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            // Header with Close Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Select Emoji',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      color: Colors.white.withValues(alpha: 0.7),
                      size: 22.w,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isPickerReady
                  ? ClipRRect(
                      child: EmojiPicker(
                        onEmojiSelected: (category, emoji) =>
                            widget.onEmojiSelected(emoji.emoji),
                        config: Config(
                          height: 330.h,
                          checkPlatformCompatibility: true,
                          emojiViewConfig: EmojiViewConfig(
                            backgroundColor: const Color(0xFF111111),
                            columns: 7,
                            emojiSizeMax: 28 * (Platform.isIOS ? 1.30 : 1.0),
                            gridPadding: EdgeInsets.symmetric(horizontal: 10.w),
                          ),
                          categoryViewConfig: const CategoryViewConfig(
                            backgroundColor: Color(0xFF111111),
                            indicatorColor: Color(0xFFFF467E),
                            iconColor: Color(0xFFC2C2C2),
                            iconColorSelected: Color(0xFFFF467E),
                          ),
                          bottomActionBarConfig: const BottomActionBarConfig(
                            backgroundColor: Color(0xFF111111),
                            buttonColor: Color(0xFF111111),
                            buttonIconColor: Color(0xFFC2C2C2),
                          ),
                          searchViewConfig: const SearchViewConfig(
                            backgroundColor: Color(0xFF111111),
                            buttonIconColor: Color(0xFFC2C2C2),
                          ),
                        ),
                      ),
                    )
                  : const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFFF467E),
                        strokeWidth: 2,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
