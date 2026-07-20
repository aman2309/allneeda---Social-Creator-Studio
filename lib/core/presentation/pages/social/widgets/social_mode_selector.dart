import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../themes/app_colors.dart';

/// Mode selector tabs and optional video timer for SocialCreatePage.
class SocialModeSelector extends StatelessWidget {
  const SocialModeSelector({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onModeTap,
    this.isRecording = false,
    this.recordingDuration = Duration.zero,
    this.isVideoMode = false,
    this.maxDurationSeconds = 60,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onModeTap;
  final bool isRecording;
  final Duration recordingDuration;
  final bool isVideoMode;
  final int maxDurationSeconds;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // _ModeSelector(
        //   labels: labels,
        //   selectedIndex: selectedIndex,
        //   onModeTap: onModeTap,
        // ),
        Container(
          height: 46.h,
          // margin: EdgeInsets.symmetric(horizontal: 16.w),
          // padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.35), // glass background
            borderRadius: BorderRadius.circular(30.r),
          ),
          child: _ModeSelector(
            labels: labels,
            selectedIndex: selectedIndex,
            onModeTap: onModeTap,
          ),
        ),
        if (isVideoMode && isRecording)
          Padding(
            padding: EdgeInsets.only(top: 12.h),
            child: _VideoTimer(
              duration: recordingDuration,
              maxDurationSeconds: maxDurationSeconds,
            ),
          ),
      ],
    );
  }
}

/// Internal mode selector list.
class _ModeSelector extends StatelessWidget {
  const _ModeSelector({
    required this.labels,
    required this.selectedIndex,
    required this.onModeTap,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onModeTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        itemBuilder: (context, index) {
          final isSelected = index == selectedIndex;
          final label = labels[index];
          final backgroundColor = isSelected
              ? AppColors.cameraModeSelected
              : AppColors.cameraModeUnselected;

          return GestureDetector(
            onTap: () => onModeTap(index),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 3.h),
              // decoration: BoxDecoration(
              //   color: backgroundColor,
              //   borderRadius: BorderRadius.circular(100.r),
              // ),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        colors: [
                          // Color(0xFF4A6CF7), // blue
                          // Color(0xFF6A5BFF), // purple-blue (same as image)
                          Color(0xFF51A2FF), // blue
                          Color(0xFFAD46FF), // purple
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      )
                    : null,
                color: isSelected ? null : AppColors.cameraModeUnselected,
                borderRadius: BorderRadius.circular(100.r),
              ),
              child: Center(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    letterSpacing: 0.2,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          );
        },
        separatorBuilder: (_, __) => SizedBox(width: 10.w),
        itemCount: labels.length,
      ),
    );
  }
}

/// Video timer display (shows current / max for 15s/60s modes).
class _VideoTimer extends StatelessWidget {
  const _VideoTimer({required this.duration, this.maxDurationSeconds = 60});

  final Duration duration;
  final int maxDurationSeconds;

  String _formatSeconds(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final current = duration.inSeconds;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${_formatSeconds(current)} / ${_formatSeconds(maxDurationSeconds)}',
          style: GoogleFonts.poppins(
            fontSize: 15.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
