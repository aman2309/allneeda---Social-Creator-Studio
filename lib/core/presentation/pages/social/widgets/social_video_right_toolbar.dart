import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_toolbar_icon_button.dart';

/// Right toolbar for video view - camera switch, flash, text, music, more options
class SocialVideoRightToolbar extends StatelessWidget {
  const SocialVideoRightToolbar({
    super.key,
    required this.onMusicTap,
    required this.isTorchOn,
    required this.onFlashToggle,
    required this.onCameraSwitch,
  });

  final VoidCallback onMusicTap;
  final bool isTorchOn;
  final VoidCallback onFlashToggle;
  final VoidCallback onCameraSwitch;

  static const String _cameraSwitchIconPath =
      'assets/icons/social/social_create_camera_switch.svg';
  static const String _flashIconPath =
      'assets/icons/social/social_create_flash.svg';
  static const String _textIconPath =
      'assets/icons/social/social_create_text.svg';
  static const String _musicIconPath =
      'assets/icons/social/social_create_music.svg';

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SocialToolbarIconButton(
          iconPath: _cameraSwitchIconPath,
          icon: Icons.flip_camera_ios,
          onTap: onCameraSwitch,
          isCircular: true,
        ),
        SizedBox(height: 16.h),
        SocialToolbarIconButton(
          iconPath: _flashIconPath,
          icon: isTorchOn ? Icons.flash_on : Icons.flash_off,
          onTap: onFlashToggle,
          isCircular: true,
        ),
        SizedBox(height: 16.h),
        SocialToolbarIconButton(
          iconPath: _textIconPath,
          icon: Icons.text_fields,
          isCircular: true,
        ),
        SizedBox(height: 16.h),
        SocialToolbarIconButton(
          iconPath: _musicIconPath,
          icon: Icons.music_note,
          onTap: onMusicTap,
          isCircular: true,
        ),
        SizedBox(height: 16.h),
        SocialToolbarIconButton(icon: Icons.expand_more, isCircular: true),
      ],
    );
  }
}
