import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart'
    show EffectItem;

/// Bottom capture controls (effects, record, upload) for SocialCreatePage.
class SocialCaptureControls extends StatelessWidget {
  const SocialCaptureControls({
    super.key,
    required this.effectsLabel,
    required this.uploadLabel,
    required this.effectsImagePath,
    required this.uploadImagePath,
    required this.isRecording,
    required this.isVideoMode,
    required this.selectedEffect,
    required this.onRecordTap,
    required this.onEffectsTap,
    required this.onUploadTap,
    this.isLiveAudioMode = false,
    this.isArModeActive = false,
    this.showEffects = true,
  });

  final String effectsLabel;
  final String uploadLabel;
  final String effectsImagePath;
  final String uploadImagePath;
  final bool isRecording;
  final bool isVideoMode;
  final EffectItem? selectedEffect;
  final VoidCallback onRecordTap;
  final VoidCallback onEffectsTap;
  final VoidCallback onUploadTap;
  final bool isLiveAudioMode;
  final bool isArModeActive;
  final bool showEffects;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Effects/Objects button - show icon when no effect, show effect image when selected
        if (showEffects) ...[
          _EffectsButton(
            label: isArModeActive ? 'Objects' : effectsLabel,
            selectedEffect: selectedEffect,
            onTap: onEffectsTap,
            isArModeActive: isArModeActive,
          ),
          SizedBox(width: 24.w),
        ],
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _RecordButton(
              isRecording: isRecording,
              isVideoMode: isVideoMode,
              selectedEffect: selectedEffect,
              onTap: onRecordTap,
              isLiveAudioMode: isLiveAudioMode,
            ),
            if (selectedEffect != null) ...[
              SizedBox(height: 4.h),
              Text(
                selectedEffect!.id == 'vote'
                    ? 'Vote'
                    : selectedEffect!.id == 'puppy'
                    ? 'Puppy'
                    : selectedEffect!.id == 'beauty'
                    ? 'Beauty'
                    : selectedEffect!.id == 'rainy'
                    ? 'Rainy'
                    : selectedEffect!.name,
                style: GoogleFonts.poppins(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  letterSpacing: 0.2,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
        SizedBox(width: 24.w),
        _SecondaryButton(
          label: uploadLabel,
          imagePath: uploadImagePath,
          onTap: onUploadTap,
        ),
      ],
    );
  }
}

/// Effects button that shows icon when no effect selected, effect image when selected
class _EffectsButton extends StatelessWidget {
  const _EffectsButton({
    required this.label,
    required this.selectedEffect,
    this.onTap,
    this.isArModeActive = false,
  });

  final String label;
  final EffectItem? selectedEffect;
  final VoidCallback? onTap;
  final bool isArModeActive;

  @override
  Widget build(BuildContext context) {
    final hasEffect =
        selectedEffect != null && selectedEffect!.imagePath.isNotEmpty;

    return GestureDetector(
      onTap: onTap ?? () {},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48.w,
            height: 48.h,
            decoration: BoxDecoration(
              gradient: hasEffect
                  ? null
                  : const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFF6B6B), Color(0xFFFF9557)],
                    ),
              color: hasEffect ? Colors.white : null,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: hasEffect
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14.r),
                    child: Image.asset(
                      selectedEffect!.imagePath,
                      width: 48.w,
                      height: 48.h,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Image.asset(
                          'assets/icons/social/solar_camera_bold.webp',
                          width: 24.w,
                          height: 24.w,
                          fit: BoxFit.contain,
                          color: Colors.white,
                          colorBlendMode: BlendMode.srcIn,
                        ),
                      ),
                    ),
                  )
                : Center(
                    child: Image.asset(
                      'assets/icons/social/solar_camera_bold.webp',
                      width: 26.w,
                      height: 26.w,
                      fit: BoxFit.contain,
                      color: Colors.white,
                      colorBlendMode: BlendMode.srcIn,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 24.w,
                      ),
                    ),
                  ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              letterSpacing: 0.2,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.label,
    required this.imagePath,
    this.onTap,
  });

  final String label;
  final String imagePath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:
          onTap ??
          () {
            // No-op by default.
          },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48.w,
            height: 48.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              image: DecorationImage(
                image: AssetImage(imagePath),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              letterSpacing: 0.2,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordButton extends StatelessWidget {
  const _RecordButton({
    required this.isRecording,
    required this.isVideoMode,
    this.selectedEffect,
    required this.onTap,
    this.isLiveAudioMode = false,
  });

  final bool isRecording;
  final bool isVideoMode;
  final EffectItem? selectedEffect;
  final VoidCallback onTap;
  final bool isLiveAudioMode;

  @override
  Widget build(BuildContext context) {
    if (isLiveAudioMode) {
      return GestureDetector(
        onTap: onTap,
        child: SvgPicture.asset(
          isRecording
              ? 'assets/icons/social/live_audio_recording_button.svg'
              : 'assets/icons/social/live_audio_play_button.svg',
          width: 80.w,
          height: 80.h,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 80.w,
            height: 80.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.w),
              color: Colors.black,
            ),
            child: Center(
              child: Icon(
                isRecording ? Icons.group : Icons.play_arrow,
                color: Colors.white,
                size: 40.w,
              ),
            ),
          ),
        ),
      );
    }

    if (isVideoMode && isRecording) {
      return GestureDetector(
        onTap: onTap,
        child: SvgPicture.asset(
          'assets/icons/social/social_create_stop_button.svg',
          width: 80.w,
          height: 80.h,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 80.w,
            height: 80.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.w),
              color: Colors.black,
            ),
            child: Center(
              child: Container(
                width: 36.w,
                height: 36.h,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  gradient: const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFFFF6B6B), Color(0xFFFF9557)],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (isVideoMode && !isRecording) {
      return GestureDetector(
        onTap: onTap,
        child: SvgPicture.asset(
          'assets/icons/social/social_create_record_button.svg',
          width: 80.w,
          height: 80.h,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 80.w,
            height: 80.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.w),
              color: Colors.black,
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80.w,
        height: 80.h,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2.w),
        ),
        child: Center(
          child: ClipOval(
            child:
                selectedEffect != null && selectedEffect!.imagePath.isNotEmpty
                ? Container(
                    width: 70.w,
                    height: 70.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selectedEffect!.backgroundColor,
                    ),
                    child: Image.asset(
                      selectedEffect!.imagePath,
                      width: 70.w,
                      height: 70.h,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 70.w,
                        height: 70.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFFF6B6B), Color(0xFFFF9557)],
                          ),
                        ),
                      ),
                    ),
                  )
                : Container(
                    width: 70.w,
                    height: 70.h,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFF6B6B), Color(0xFFFF9557)],
                      ),
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/icons/social/solar_camera_bold.webp',
                        width: 36.w,
                        height: 36.w,
                        fit: BoxFit.contain,
                        color: Colors.white,
                        colorBlendMode: BlendMode.srcIn,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 32.w,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
