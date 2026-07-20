import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/widgets/create_post_audio_preview.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_draggable_layer.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';

/// Full-screen audio preview shown after the text editor (audio posts only).
/// User drags text into place, then taps Done to return to create post.
class SocialAudioTextOverlayPreviewPage extends StatefulWidget {
  const SocialAudioTextOverlayPreviewPage({
    super.key,
    required this.audioPath,
    required this.audioBgHex,
    required this.overlay,
  });

  final String audioPath;
  final String? audioBgHex;
  final SocialTextOverlayItem overlay;

  @override
  State<SocialAudioTextOverlayPreviewPage> createState() =>
      _SocialAudioTextOverlayPreviewPageState();
}

class _SocialAudioTextOverlayPreviewPageState
    extends State<SocialAudioTextOverlayPreviewPage> {
  late SocialTextOverlayItem _overlay;

  @override
  void initState() {
    super.initState();
    _overlay = widget.overlay;
  }

  Color _parseBgColor() {
    final hex = widget.audioBgHex;
    if (hex == null || !hex.startsWith('#') || hex.length < 7) {
      return const Color(0xFFFF8383);
    }
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFFFF8383);
    }
  }

  void _onDone() {
    Navigator.of(context).pop(_overlay);
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _parseBgColor();

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 40.w,
                      height: 40.w,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Position your text',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _onDone,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      child: Text(
                        'Done',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18.r),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final containerSize = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          ColoredBox(color: bgColor),
                          CreatePostAudioPreview(
                            audioPath: widget.audioPath,
                            audioBgHex: widget.audioBgHex,
                          ),
                          SocialTextOverlayDraggableLayer(
                            overlays: [_overlay],
                            containerSize: containerSize,
                            mediaAspectRatio: 9 / 16,
                            fallbackSourceSize:
                                SocialTextOverlayItem.overlayCanvasSize(
                                  context,
                                ),
                            onOverlayUpdated: (updated) {
                              setState(() => _overlay = updated);
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Text(
                'Drag text to move it',
                style: GoogleFonts.poppins(
                  color: Colors.white54,
                  fontSize: 13.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
