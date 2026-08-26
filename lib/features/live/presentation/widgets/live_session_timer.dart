import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/social_media_live_provider.dart';

class LiveSessionTimer extends StatefulWidget {
  const LiveSessionTimer({super.key, this.style});

  final TextStyle? style;

  @override
  State<LiveSessionTimer> createState() => _LiveSessionTimerState();
}

class _LiveSessionTimerState extends State<LiveSessionTimer> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        final provider = context.read<SocialMediaLiveProvider>();
        if (provider.sessionClock?.isRunning == true) {
          setState(() {});
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes.$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SocialMediaLiveProvider>(
      builder: (context, provider, _) {
        final clock = provider.sessionClock;
        final duration = clock?.currentDuration ?? Duration.zero;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6.w,
              height: 6.w,
              decoration: const BoxDecoration(
                color: Color(0xFFF94444),
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 6.w),
            Text(
              _formatDuration(duration),
              style:
                  widget.style ??
                  GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        );
      },
    );
  }
}
