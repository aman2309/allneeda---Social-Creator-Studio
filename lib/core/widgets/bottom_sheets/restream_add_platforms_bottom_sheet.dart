import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

/// Bottom sheet shown when user has no platforms connected to Restream
/// Guides user to add platforms on restream.io
class RestreamAddPlatformsBottomSheet extends StatelessWidget {
  const RestreamAddPlatformsBottomSheet({
    super.key,
    this.streamKey,
    this.rtmpUrl,
  });

  final String? streamKey;
  final String? rtmpUrl;

  /// Shows the bottom sheet and returns true if user wants to continue anyway
  static Future<bool> show(
    BuildContext context, {
    String? streamKey,
    String? rtmpUrl,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RestreamAddPlatformsBottomSheet(
        streamKey: streamKey,
        rtmpUrl: rtmpUrl,
      ),
    );
    return result ?? false;
  }

  Future<void> _openRestreamChannels() async {
    final uri = Uri.parse('https://restream.io/channel');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.9;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),

                // Warning icon
                Center(
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange,
                      size: 48.w,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),

                // Title
                Text(
                  'No Platforms Connected',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 12.h),

                // Description
                Text(
                  'You haven\'t connected any social media platforms to your Restream account yet. Add platforms like YouTube, Facebook, Twitch, or Instagram to broadcast simultaneously.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.7),
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 24.h),

                // Platform icons row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _PlatformIcon(
                      icon: Icons.play_circle_fill,
                      color: Colors.red,
                      label: 'YouTube',
                    ),
                    SizedBox(width: 16.w),
                    _PlatformIcon(
                      icon: Icons.facebook,
                      color: Colors.blue,
                      label: 'Facebook',
                    ),
                    SizedBox(width: 16.w),
                    _PlatformIcon(
                      icon: Icons.live_tv,
                      color: Colors.purple,
                      label: 'Twitch',
                    ),
                    SizedBox(width: 16.w),
                    _PlatformIcon(
                      icon: Icons.camera_alt,
                      color: Colors.pink,
                      label: 'Instagram',
                    ),
                  ],
                ),
                SizedBox(height: 24.h),

                // Stream Key Info
                if (streamKey != null && streamKey!.isNotEmpty) ...[
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2A2A),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Stream Key',
                          style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        if (rtmpUrl != null) ...[
                          _CopyableField(label: 'RTMP URL', value: rtmpUrl!),
                          SizedBox(height: 8.h),
                        ],
                        _CopyableField(
                          label: 'Stream Key',
                          value: streamKey!,
                          isSecret: true,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),
                ],

                // Steps
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How to add platforms:',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      _StepItem(number: '1', text: 'Go to restream.io'),
                      SizedBox(height: 8.h),
                      _StepItem(
                        number: '2',
                        text: 'Click on "Channels" or "Destinations"',
                      ),
                      SizedBox(height: 8.h),
                      _StepItem(
                        number: '3',
                        text: 'Add your social media accounts',
                      ),
                      SizedBox(height: 8.h),
                      _StepItem(number: '4', text: 'Come back and go live!'),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),

                // Open Restream button
                ElevatedButton.icon(
                  onPressed: _openRestreamChannels,
                  icon: Icon(Icons.open_in_new, size: 20.w),
                  label: Text(
                    'Open Restream Channels',
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                ),
                SizedBox(height: 12.h),

                // Continue anyway button
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(
                    'Continue Without Platforms',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlatformIcon extends StatelessWidget {
  const _PlatformIcon({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24.w),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

class _StepItem extends StatelessWidget {
  const _StepItem({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 24.w,
          height: 24.w,
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.blue,
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ),
      ],
    );
  }
}

class _CopyableField extends StatefulWidget {
  const _CopyableField({
    required this.label,
    required this.value,
    this.isSecret = false,
  });

  final String label;
  final String value;
  final bool isSecret;

  @override
  State<_CopyableField> createState() => _CopyableFieldState();
}

class _CopyableFieldState extends State<_CopyableField> {
  bool _isVisible = false;
  bool _copied = false;

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: widget.value));
    setState(() {
      _copied = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.label} copied to clipboard'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copied = false;
        });
      }
    });
  }

  String _getMaskedValue() {
    if (widget.value.length <= 8) {
      return '*' * widget.value.length;
    }
    return '${widget.value.substring(0, 4)}${'*' * (widget.value.length - 8)}${widget.value.substring(widget.value.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: GoogleFonts.poppins(
            fontSize: 11.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.5),
          ),
        ),
        SizedBox(height: 4.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.isSecret && !_isVisible
                      ? _getMaskedValue()
                      : widget.value,
                  style: GoogleFonts.robotoMono(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.isSecret) ...[
                SizedBox(width: 8.w),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isVisible = !_isVisible;
                    });
                  },
                  child: Icon(
                    _isVisible ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white.withValues(alpha: 0.5),
                    size: 18.w,
                  ),
                ),
              ],
              SizedBox(width: 8.w),
              GestureDetector(
                onTap: _copyToClipboard,
                child: Icon(
                  _copied ? Icons.check : Icons.copy,
                  color: _copied
                      ? Colors.green
                      : Colors.white.withValues(alpha: 0.5),
                  size: 18.w,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
