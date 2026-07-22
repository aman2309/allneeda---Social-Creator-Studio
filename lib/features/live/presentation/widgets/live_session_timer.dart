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
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SocialMediaLiveProvider>(
      builder: (context, provider, _) {
        final clock = provider.sessionClock;
        final duration = clock?.currentDuration ?? Duration.zero;

        return Text(
          _formatDuration(duration),
          style:
              widget.style ??
              GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
              ),
        );
      },
    );
  }
}
