import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';

/// Positions and interaction for a single overlay inside a media rect.
class _OverlayLayout {
  const _OverlayLayout({
    required this.overlay,
    required this.displayTopLeft,
    required this.boxWidth,
    required this.boxHeight,
    required this.textWidget,
  });

  final SocialTextOverlayItem overlay;
  final Offset displayTopLeft;
  final double boxWidth;
  final double boxHeight;
  final Widget textWidget;
}

/// Draggable text overlays aligned to the visible media rect (create-post preview).
class SocialTextOverlayDraggableLayer extends StatelessWidget {
  const SocialTextOverlayDraggableLayer({
    super.key,
    required this.overlays,
    required this.containerSize,
    required this.onOverlayUpdated,
    this.onOverlayTap,
    this.onOverlayDeleted,
    this.mediaAspectRatio,
    this.fallbackSourceSize,
    this.videoPixelSize,
    this.mirrorHorizontal = false,
    this.mediaFit = BoxFit.contain,
  });

  final List<SocialTextOverlayItem> overlays;
  final Size containerSize;
  final ValueChanged<SocialTextOverlayItem> onOverlayUpdated;
  final ValueChanged<SocialTextOverlayItem>? onOverlayTap;
  final ValueChanged<String>? onOverlayDeleted;
  final double? mediaAspectRatio;
  final Size? fallbackSourceSize;
  final Size? videoPixelSize;
  final bool mirrorHorizontal;
  final BoxFit mediaFit;

  @override
  Widget build(BuildContext context) {
    if (overlays.isEmpty) return const SizedBox.shrink();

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
    final layouts = <_OverlayLayout>[];

    for (final overlay in overlays) {
      final layout = _layoutForOverlay(
        overlay: overlay,
        mediaRect: mediaRect,
        sourceFallback: sourceFallback,
      );
      if (layout != null) layouts.add(layout);
    }

    return ClipRect(
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: layouts.map((layout) {
          return Positioned(
            left: layout.displayTopLeft.dx,
            top: layout.displayTopLeft.dy,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOverlayTap == null
                  ? null
                  : () => onOverlayTap!(layout.overlay),
              onPanUpdate: (details) {
                final newLeft = (layout.displayTopLeft.dx + details.delta.dx)
                    .clamp(mediaRect.left, mediaRect.right - layout.boxWidth);
                final newTop = (layout.displayTopLeft.dy + details.delta.dy)
                    .clamp(mediaRect.top, mediaRect.bottom - layout.boxHeight);
                final newDisplay = Offset(newLeft, newTop);
                final source = sourceFallback;
                final newPosition =
                    SocialTextOverlayItem.sourcePositionFromDisplayTopLeft(
                      displayTopLeft: newDisplay,
                      mediaRect: mediaRect,
                      sourceCanvasSize: source,
                    );

                final aspect = mediaRect.width / mediaRect.height;
                final normX =
                    ((newDisplay.dx - mediaRect.left) / mediaRect.width).clamp(
                      0.0,
                      1.0,
                    );
                final normY =
                    ((newDisplay.dy - mediaRect.top) / mediaRect.height).clamp(
                      0.0,
                      1.0,
                    );

                onOverlayUpdated(
                  layout.overlay.copyWith(
                    position: newPosition,
                    normalizedX: normX,
                    normalizedY: normY,
                    referenceMediaAspect: aspect,
                    originalCanvasSize: source,
                  ),
                );
              },
              onPanEnd: (_) {
                if (onOverlayDeleted == null) return;
                if (layout.displayTopLeft.dy > containerSize.height * 0.82) {
                  onOverlayDeleted!(layout.overlay.id);
                }
              },
              child: layout.textWidget,
            ),
          );
        }).toList(),
      ),
    );
  }

  _OverlayLayout? _layoutForOverlay({
    required SocialTextOverlayItem overlay,
    required Rect mediaRect,
    required Size sourceFallback,
  }) {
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
      displayTopLeft = mediaFit == BoxFit.cover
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

    final child = overlay.hasBackground
        ? Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color:
                  overlay.backgroundColor ??
                  Colors.black.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: textWidget,
          )
        : Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            child: textWidget,
          );

    return _OverlayLayout(
      overlay: overlay,
      displayTopLeft: Offset(left, top),
      boxWidth: boxWidth,
      boxHeight: boxHeight,
      textWidget: child,
    );
  }
}
