import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';

/// Live streaming option type
enum LiveOptionType { video, audio }

/// Bottom sheet for selecting live streaming options
class LiveOptionsBottomSheet extends StatelessWidget {
  const LiveOptionsBottomSheet({super.key});

  static Future<LiveOptionType?> show(BuildContext context) {
    return showModalBottomSheet<LiveOptionType>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const LiveOptionsBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final liveWithVideoLabel =
        localizations.translate('socialLiveWithVideo') ?? 'Live with Video';
    final liveWithAudioLabel =
        localizations.translate('socialLiveWithAudio') ??
        'Live with only Audio';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111111),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              margin: EdgeInsets.only(top: 6.5.h),
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFF9B9B9B),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            SizedBox(height: 15.h),
            // Live with Video option
            _LiveOption(
              iconPath: 'assets/icons/social/live_video_icon.svg',
              label: liveWithVideoLabel,
              onTap: () => Navigator.of(context).pop(LiveOptionType.video),
            ),
            SizedBox(height: 10.h),
            // Live with Audio option
            _LiveOption(
              iconPath: 'assets/icons/social/live_audio_icon.svg',
              label: liveWithAudioLabel,
              onTap: () => Navigator.of(context).pop(LiveOptionType.audio),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

/// Individual live option button
class _LiveOption extends StatelessWidget {
  const _LiveOption({
    required this.iconPath,
    required this.label,
    required this.onTap,
  });

  final String iconPath;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 13.w),
        height: 60.h,
        decoration: BoxDecoration(
          color: const Color(0xFF353536),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            SizedBox(width: 21.w),
            SvgPicture.asset(
              iconPath,
              width: 18.w,
              height: 18.h,
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
              errorBuilder: (context, error, stackTrace) =>
                  Icon(Icons.help_outline, color: Colors.white, size: 18.w),
            ),
            SizedBox(width: 10.w),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 15.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                letterSpacing: 0.2,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
