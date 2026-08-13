import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';

/// Renders text overlays aligned to the visible media rect inside a container.
class SocialTextOverlayPreviewLayer extends StatelessWidget {
  const SocialTextOverlayPreviewLayer({
    super.key,
    required this.overlays,
    required this.containerSize,
    this.mediaAspectRatio,
    this.fallbackSourceSize,
    this.videoPixelSize,
    this.mirrorHorizontal = false,
    this.mediaFit = BoxFit.contain,
  });

  final List<SocialTextOverlayItem> overlays;
  final Size containerSize;
  final double? mediaAspectRatio;
  final Size? fallbackSourceSize;
  final Size? videoPixelSize;
  final bool mirrorHorizontal;

  /// How media is drawn inside [containerSize]. Use [BoxFit.cover] for camera /
  /// create-post video preview so overlays align with the visible frame.
  final BoxFit mediaFit;

  @override
  Widget build(BuildContext context) {
    if (overlays.isEmpty) {
      return const SizedBox.shrink();
    }

    final useCover = mediaFit == BoxFit.cover;
    final mediaRect = useCover
        ? (Offset.zero & containerSize)
        : (mediaAspectRatio != null && mediaAspectRatio! > 0
              ? SocialTextOverlayItem.mediaDisplayRectForContain(
                  containerSize: containerSize,
                  mediaAspectRatio: mediaAspectRatio!,
                )
              : Offset.zero & containerSize);

    final sourceFallback = fallbackSourceSize ?? containerSize;

    return ClipRect(
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: overlays.map((overlay) {
          final source = overlay.originalCanvasSize ?? sourceFallback;
          final displayText = overlay.isUppercase
              ? overlay.text.toUpperCase()
              : overlay.text;

          final fontSize = overlay.fontSize.sp.clamp(12.0, 72.0);
          final textStyle = overlay.googleTextStyle(fontSize);

          final textPainter = TextPainter(
            text: TextSpan(text: displayText, style: textStyle),
            textAlign: overlay.alignment,
            textDirection: TextDirection.ltr,
          );
          textPainter.layout(
            maxWidth: SocialTextOverlayItem.overlayMaxTextWidth(
              Size(mediaRect.width, mediaRect.height),
            ),
          );

          late Offset displayTopLeft;

          if (videoPixelSize != null &&
              videoPixelSize!.width > 0 &&
              videoPixelSize!.height > 0) {
            var videoPos = overlay.resolveVideoPixelPosition(videoPixelSize!);

            if (mirrorHorizontal) {
              videoPos = Offset(
                videoPixelSize!.width - videoPos.dx - textPainter.width,
                videoPos.dy,
              );
            }

            displayTopLeft = useCover
                ? SocialTextOverlayItem.mapVideoPixelToCoverDisplay(
                    videoPixelPosition: videoPos,
                    videoPixelSize: videoPixelSize!,
                    viewportSize: containerSize,
                  )
                : SocialTextOverlayItem.mapVideoPixelToContainDisplay(
                    videoPixelPosition: videoPos,
                    videoPixelSize: videoPixelSize!,
                    displayRect: mediaRect,
                  );
          } else {
            final scaled = overlay.positionInTargetSize(
              Size(mediaRect.width, mediaRect.height),
              sourceCanvasSize: source,
            );
            displayTopLeft = Offset(
              mediaRect.left + scaled.dx,
              mediaRect.top + scaled.dy,
            );
          }

          final padH = overlay.hasBackground ? 20.0 : 16.0;
          final padV = overlay.hasBackground ? 12.0 : 8.0;
          final boxWidth = textPainter.width + padH;
          final boxHeight = textPainter.height + padV;

          final left = displayTopLeft.dx.clamp(
            mediaRect.left,
            mediaRect.right - boxWidth,
          );
          final top = displayTopLeft.dy.clamp(
            mediaRect.top,
            mediaRect.bottom - boxHeight,
          );

          final maxLineWidth = SocialTextOverlayItem.overlayMaxTextWidth(
            Size(mediaRect.width, mediaRect.height),
          );
          // Intrinsic width (maxWidth only) — must match camera capture overlay so
          // centered text does not shift inside an oversized fixed-width box.
          final textWidget = ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxLineWidth),
            child: Text(
              displayText,
              textAlign: overlay.alignment,
              softWrap: true,
              overflow: TextOverflow.visible,
              style: textStyle,
            ),
          );

          return Positioned(
            left: left,
            top: top,
            child: IgnorePointer(
              child: overlay.hasBackground
                  ? Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color:
                            overlay.backgroundColor ??
                            Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: textWidget,
                    )
                  : textWidget,
            ),
          );
        }).toList(),
      ),
    );
  }
}
