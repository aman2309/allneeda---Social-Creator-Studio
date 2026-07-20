import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_mic_slider_control.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_toolbar_icon_button.dart';

/// Right toolbar with square icon buttons
class SocialRightToolbar extends StatelessWidget {
  const SocialRightToolbar({
    super.key,
    required this.isMicExpanded,
    required this.isTorchOn,
    required this.onToggleMic,
    required this.onMusicTap,
    required this.onCameraSwitch,
    required this.onFlashToggle,
    required this.onTextTap,
  });

  final bool isMicExpanded;
  final bool isTorchOn;
  final VoidCallback onToggleMic;
  final VoidCallback onMusicTap;
  final VoidCallback onCameraSwitch;
  final VoidCallback onFlashToggle;
  final VoidCallback onTextTap;

  static const String _cameraSwitchIconPath =
      'assets/icons/social/social_create_camera_switch.svg';
  static const String _flashIconPath =
      'assets/icons/social/social_create_flash.svg';
  static const String _textIconPath =
      'assets/icons/social/social_create_text.svg';
  static const String _musicIconPath =
      'assets/icons/social/social_create_music.svg';
  static const String _micIconPath =
      'assets/icons/social/social_create_mic.svg';

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SocialToolbarIconButton(
          iconPath: _cameraSwitchIconPath,
          icon: Icons.flip_camera_ios,
          onTap: onCameraSwitch,
        ),
        SizedBox(height: 16.h),
        SocialToolbarIconButton(
          iconPath: _flashIconPath,
          icon: isTorchOn ? Icons.flash_on : Icons.flash_off,
          onTap: onFlashToggle,
        ),

        ///COMMENT THIS SECTION FOR NOW
        // SizedBox(height: 16.h),
        // SocialToolbarIconButton(
        //   iconPath: _textIconPath,
        //   icon: Icons.text_fields,
        //   onTap: onTextTap,
        // ),
        // SizedBox(height: 16.h),
        // SocialToolbarIconButton(
        //   iconPath: _musicIconPath,
        //   icon: Icons.music_note,
        //   onTap: onMusicTap,
        //   isCircular: true,
        // ),
        // isMicExpanded
        //     ? Column(
        //         children: [
        //           SizedBox(height: 16.h),
        //           SocialToolbarIconButton(
        //             iconPath: _micIconPath,
        //             icon: Icons.mic,
        //             onTap: () {
        //               context.push(AppRoutes.socialAudioRecord);
        //             },
        //           ),
        //         ],
        //       )
        //     : const SizedBox(),
        // SocialMicSliderControl(
        //   isExpanded: isMicExpanded,
        //   onToggle: onToggleMic,
        // ),
      ],
    );
  }
}
