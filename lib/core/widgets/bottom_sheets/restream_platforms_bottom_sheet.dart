import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

/// Unified bottom sheet shown after Restream OAuth connection
/// Shows current connected platforms and option to add more
class RestreamPlatformsBottomSheet extends StatelessWidget {
  const RestreamPlatformsBottomSheet({
    super.key,
    this.streamKey,
    this.rtmpUrl,
    this.connectedPlatforms = const [],
  });

  final String? streamKey;
  final String? rtmpUrl;
  final List<Map<String, dynamic>> connectedPlatforms;

  /// Shows the bottom sheet and returns true if user wants to continue
  static Future<bool> show(
    BuildContext context, {
    String? streamKey,
    String? rtmpUrl,
    List<Map<String, dynamic>> connectedPlatforms = const [],
  }) async {
    debugPrint('==============================================');
    debugPrint('RestreamPlatformsBottomSheet: show() CALLED');
    debugPrint('==============================================');
    debugPrint(
      'RestreamPlatformsBottomSheet: Stream Key: ${streamKey != null ? "provided (${streamKey.length} chars)" : "null"}',
    );
    debugPrint('RestreamPlatformsBottomSheet: RTMP URL: $rtmpUrl');
    debugPrint(
      'RestreamPlatformsBottomSheet: Connected Platforms: ${connectedPlatforms.length}',
    );
    for (int i = 0; i < connectedPlatforms.length; i++) {
      debugPrint(
        'RestreamPlatformsBottomSheet: Platform[$i]: ${connectedPlatforms[i]}',
      );
    }
    debugPrint(
      'RestreamPlatformsBottomSheet: Context mounted: ${context.mounted}',
    );

    if (!context.mounted) {
      debugPrint('RestreamPlatformsBottomSheet: ERROR - Context not mounted!');
      return true; // Continue anyway
    }

    try {
      debugPrint(
        'RestreamPlatformsBottomSheet: Calling showModalBottomSheet...',
      );
      final result = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        isDismissible: false, // Prevent accidental dismissal
        enableDrag: true,
        builder: (sheetContext) {
          debugPrint(
            'RestreamPlatformsBottomSheet: Builder CALLED - sheet is rendering',
          );
          return RestreamPlatformsBottomSheet(
            streamKey: streamKey,
            rtmpUrl: rtmpUrl,
            connectedPlatforms: connectedPlatforms,
          );
        },
      );
      debugPrint('==============================================');
      debugPrint('RestreamPlatformsBottomSheet: RESULT = $result');
      debugPrint('==============================================');
      return result ?? true; // Default to continue if dismissed
    } catch (e, stackTrace) {
      debugPrint('==============================================');
      debugPrint('RestreamPlatformsBottomSheet: ERROR showing bottom sheet');
      debugPrint('RestreamPlatformsBottomSheet: Error: $e');
      debugPrint('RestreamPlatformsBottomSheet: Stack trace: $stackTrace');
      debugPrint('==============================================');
      rethrow;
    }
  }

  Future<void> _openRestreamChannels() async {
    final uri = Uri.parse('https://restream.io/channel');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Color _getPlatformColor(String platform) {
    switch (platform.toLowerCase()) {
      case 'youtube':
        return Colors.red;
      case 'facebook':
        return Colors.blue;
      case 'twitch':
        return Colors.purple;
      case 'instagram':
        return Colors.pink;
      case 'twitter':
      case 'twitter/x':
        return Colors.lightBlue;
      case 'linkedin':
        return Colors.blueAccent;
      case 'tiktok':
        return Colors.black;
      default:
        return Colors.grey;
    }
  }

  IconData _getPlatformIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'youtube':
        return Icons.play_circle_fill;
      case 'facebook':
        return Icons.facebook;
      case 'twitch':
        return Icons.live_tv;
      case 'instagram':
        return Icons.camera_alt;
      case 'twitter':
      case 'twitter/x':
        return Icons.alternate_email;
      case 'linkedin':
        return Icons.work;
      case 'tiktok':
        return Icons.music_note;
      default:
        return Icons.live_tv;
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.9;
    final enabledPlatforms = connectedPlatforms
        .where((p) => p['enabled'] == true)
        .toList();
    final hasPlatforms = enabledPlatforms.isNotEmpty;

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

                // Success icon
                Center(
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 48.w,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),

                // Title
                Text(
                  'Restream Connected',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8.h),

                // Description
                Text(
                  hasPlatforms
                      ? 'Your stream will broadcast to the connected platforms below. You can add more platforms anytime.'
                      : 'Connect social media platforms to broadcast simultaneously. Add platforms like YouTube, Facebook, Twitch, or Instagram.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.7),
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 24.h),

                // Current connected platforms section
                if (hasPlatforms) ...[
                  Text(
                    'Connected Platforms',
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  ...enabledPlatforms.map((channel) {
                    final platform = channel['platform'] ?? 'Unknown';
                    final name = channel['name'] ?? '';
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2A2A),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40.w,
                              height: 40.w,
                              decoration: BoxDecoration(
                                color: _getPlatformColor(
                                  platform,
                                ).withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _getPlatformIcon(platform),
                                color: _getPlatformColor(platform),
                                size: 20.w,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    platform,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (name.isNotEmpty)
                                    Text(
                                      name,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.white.withValues(
                                          alpha: 0.6,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 20.w,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  SizedBox(height: 20.h),
                ] else ...[
                  // No platforms message
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: Colors.orange.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.orange,
                          size: 24.w,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Text(
                            'No platforms connected yet. Add platforms to start broadcasting.',
                            style: GoogleFonts.poppins(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],

                // Stream credentials section removed - not shown to users

                // Add Platform button
                ElevatedButton.icon(
                  onPressed: _openRestreamChannels,
                  icon: Icon(Icons.add_circle_outline, size: 20.w),
                  label: Text(
                    hasPlatforms ? 'Add More Platforms' : 'Add Platforms',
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

                // Continue button
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Continue to Live',
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

class _CopyableField extends StatefulWidget {
  const _CopyableField({required this.label, required this.value})
    : isSecret = false;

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
