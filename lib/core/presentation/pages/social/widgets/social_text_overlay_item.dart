import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Google Font family cluster for social camera / reel text overlays.
/// Weight and style are stored separately on [SocialTextOverlayItem].
enum SocialOverlayFontFamily {
  poppins,
  dancingScript,
  oswald,
  playfairDisplay,
  raleway,
}

/// Represents a text overlay item on the camera preview
class SocialTextOverlayItem {
  const SocialTextOverlayItem({
    required this.id,
    required this.text,
    required this.position,
    required this.color,
    required this.alignment,
    required this.hasBackground,
    required this.fontSize,
    this.backgroundColor,
    this.fontWeight = FontWeight.w500,
    this.fontStyle = FontStyle.normal,
    this.isUppercase = false,
    this.overlayFontFamily = SocialOverlayFontFamily.poppins,
    this.originalCanvasSize,
    this.normalizedX,
    this.normalizedY,
    this.referenceMediaAspect,
  });

  final String id;
  final String text;
  final Offset position;
  final Color color;
  final TextAlign alignment;
  final bool hasBackground;
  final double fontSize;

  /// Background color when hasBackground is true. Defaults to black with opacity.
  final Color? backgroundColor;

  /// Font weight (e.g. bold)
  final FontWeight fontWeight;

  /// Font style (e.g. italic)
  final FontStyle fontStyle;

  /// Whether to display text in uppercase
  final bool isUppercase;

  /// Font stack for preview, image burn-in, and video overlay PNGs.
  final SocialOverlayFontFamily overlayFontFamily;

  final Size? originalCanvasSize;

  /// 0–1 position inside the cover-visible media area (stable across resolutions).
  final double? normalizedX;
  final double? normalizedY;

  /// contentWidth / contentHeight used when [normalizedX]/[normalizedY] were set.
  final double? referenceMediaAspect;

  /// Max line width for overlay text — shared by editor, capture, preview, and burn-in.
  ///
  /// Pass [horizontalInset] (e.g. `56.w * 2` from the camera text editor) so line
  /// breaks while recording match the writing screen.
  static double overlayMaxTextWidth(
    Size canvasSize, {
    double fraction = 0.85,
    double horizontalInset = 0,
  }) {
    if (canvasSize.width <= 0) return 0;
    if (horizontalInset > 0) {
      return (canvasSize.width - horizontalInset).clamp(0.0, canvasSize.width);
    }
    return canvasSize.width * fraction;
  }

  /// Resolves [TextAlign.start] / [TextAlign.end] using [textDirection].
  static TextAlign resolveAlignmentForDirection(
    TextAlign alignment,
    TextDirection textDirection,
  ) {
    switch (alignment) {
      case TextAlign.start:
        return textDirection == TextDirection.rtl
            ? TextAlign.right
            : TextAlign.left;
      case TextAlign.end:
        return textDirection == TextDirection.rtl
            ? TextAlign.left
            : TextAlign.right;
      default:
        return alignment;
    }
  }

  /// Top-left offset that places [text] horizontally per [alignment] and
  /// vertically in the middle of the visible preview (above bottom controls).
  static Offset computeCenteredPosition({
    required Size canvasSize,
    required String text,
    required TextStyle textStyle,
    bool hasBackground = false,
    double topInsetFraction = 0.10,
    double bottomInsetFraction = 0.30,
    TextAlign alignment = TextAlign.center,
    TextDirection textDirection = TextDirection.ltr,
    double? maxTextWidth,
  }) {
    final resolved = resolveAlignmentForDirection(alignment, textDirection);

    final textPainter = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textAlign: resolved == TextAlign.justify ? TextAlign.left : resolved,
      textDirection: textDirection,
    );
    final lineWidth = maxTextWidth ?? overlayMaxTextWidth(canvasSize);
    textPainter.layout(maxWidth: lineWidth);

    final padH = hasBackground ? 20.0 : 16.0;
    final padV = hasBackground ? 12.0 : 8.0;
    final boxWidth = textPainter.width + padH;
    final boxHeight = textPainter.height + padV;

    final horizontalMargin = ((canvasSize.width - lineWidth) / 2).clamp(
      8.0,
      canvasSize.width,
    );

    late double dx;
    switch (resolved) {
      case TextAlign.left:
        dx = horizontalMargin;
        break;
      case TextAlign.right:
        dx = canvasSize.width - boxWidth - horizontalMargin;
        break;
      case TextAlign.center:
      case TextAlign.justify:
        dx = (canvasSize.width - boxWidth) / 2;
        break;
      default:
        dx = (canvasSize.width - boxWidth) / 2;
        break;
    }

    final maxDx = (canvasSize.width - boxWidth).clamp(0.0, canvasSize.width);
    dx = dx.clamp(0.0, maxDx);

    final usableTop = canvasSize.height * topInsetFraction;
    final usableBottom = canvasSize.height * (1 - bottomInsetFraction);
    final usableHeight = (usableBottom - usableTop).clamp(
      0.0,
      canvasSize.height,
    );
    final dy = (usableTop + (usableHeight - boxHeight) / 2).clamp(
      0.0,
      canvasSize.height,
    );

    return Offset(dx, dy);
  }

  /// Top-left offset for [TextPainter.paint] on a canvas, honoring [alignment].
  static Offset paintOffsetForAlignedText({
    required Size canvasSize,
    required TextPainter textPainter,
    required TextAlign alignment,
    TextDirection textDirection = TextDirection.ltr,
    double horizontalMargin = 48.0,
    bool verticallyCenter = true,
    double verticalTop = 0,
  }) {
    final resolved = resolveAlignmentForDirection(alignment, textDirection);
    final w = textPainter.width;
    final h = textPainter.height;

    late double dx;
    switch (resolved) {
      case TextAlign.left:
        dx = horizontalMargin;
        break;
      case TextAlign.right:
        dx = canvasSize.width - w - horizontalMargin;
        break;
      default:
        dx = (canvasSize.width - w) / 2;
    }
    final maxDx = (canvasSize.width - w).clamp(0.0, canvasSize.width);
    dx = dx.clamp(0.0, maxDx);

    final dy = verticallyCenter ? (canvasSize.height - h) / 2 : verticalTop;
    final maxDy = (canvasSize.height - h).clamp(0.0, canvasSize.height);
    return Offset(dx, dy.clamp(0.0, maxDy));
  }

  /// Display top-left inside [mediaRect] → position in [sourceCanvasSize].
  static Offset sourcePositionFromDisplayTopLeft({
    required Offset displayTopLeft,
    required Rect mediaRect,
    required Size sourceCanvasSize,
  }) {
    if (mediaRect.width <= 0 ||
        mediaRect.height <= 0 ||
        sourceCanvasSize.width <= 0 ||
        sourceCanvasSize.height <= 0) {
      return displayTopLeft;
    }
    final localX = (displayTopLeft.dx - mediaRect.left).clamp(
      0.0,
      mediaRect.width,
    );
    final localY = (displayTopLeft.dy - mediaRect.top).clamp(
      0.0,
      mediaRect.height,
    );
    return Offset(
      localX * sourceCanvasSize.width / mediaRect.width,
      localY * sourceCanvasSize.height / mediaRect.height,
    );
  }

  /// Maps a position from [originalCanvasSize] (or [originalCanvasSize] on the item)
  /// into [targetSize] coordinates.
  Offset positionInTargetSize(Size targetSize, {Size? sourceCanvasSize}) {
    final source = sourceCanvasSize ?? originalCanvasSize ?? targetSize;
    if (source.width <= 0 || source.height <= 0) {
      return position;
    }
    return Offset(
      position.dx * targetSize.width / source.width,
      position.dy * targetSize.height / source.height,
    );
  }

  /// Rect where media is drawn with [BoxFit.contain] inside [containerSize].
  static Rect mediaDisplayRectForContain({
    required Size containerSize,
    required double mediaAspectRatio,
  }) {
    if (containerSize.width <= 0 ||
        containerSize.height <= 0 ||
        mediaAspectRatio <= 0) {
      return Offset.zero & containerSize;
    }

    final containerAspect = containerSize.width / containerSize.height;
    late double displayWidth;
    late double displayHeight;

    if (mediaAspectRatio > containerAspect) {
      displayWidth = containerSize.width;
      displayHeight = containerSize.width / mediaAspectRatio;
    } else {
      displayHeight = containerSize.height;
      displayWidth = containerSize.height * mediaAspectRatio;
    }

    return Rect.fromLTWH(
      (containerSize.width - displayWidth) / 2,
      (containerSize.height - displayHeight) / 2,
      displayWidth,
      displayHeight,
    );
  }

  /// Coordinate space for draggable overlays on the camera screen (inside [SafeArea]).
  static Size overlayCanvasSize(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Size(
      mq.size.width,
      mq.size.height - mq.padding.top - mq.padding.bottom,
    );
  }

  /// Maps overlay position to video pixels (same independent X/Y scale as image burn).
  static Offset mapPositionToVideoPixels({
    required Offset position,
    required Size sourceCanvasSize,
    required Size videoPixelSize,
  }) {
    if (sourceCanvasSize.width <= 0 || sourceCanvasSize.height <= 0) {
      return position;
    }
    return Offset(
      position.dx * videoPixelSize.width / sourceCanvasSize.width,
      position.dy * videoPixelSize.height / sourceCanvasSize.height,
    );
  }

  static double mapFontSizeToVideoPixels({
    required double fontSize,
    required Size sourceCanvasSize,
    required Size videoPixelSize,
  }) {
    if (sourceCanvasSize.width <= 0) {
      return fontSize;
    }
    return fontSize * videoPixelSize.width / sourceCanvasSize.width;
  }

  /// Maps a screen-space overlay position into recorded video pixels when the
  /// camera preview uses [BoxFit.cover] (cropped to fill the screen).
  static Offset mapScreenPositionToCoverVideo({
    required Offset screenPosition,
    required Size screenSize,
    required Size videoSize,
  }) {
    if (screenSize.width <= 0 ||
        screenSize.height <= 0 ||
        videoSize.width <= 0 ||
        videoSize.height <= 0) {
      return screenPosition;
    }

    final screenAspect = screenSize.width / screenSize.height;
    final videoAspect = videoSize.width / videoSize.height;

    if (videoAspect > screenAspect) {
      final scale = videoSize.height / screenSize.height;
      final visibleScreenWidth = videoSize.width / scale;
      final offsetX = (screenSize.width - visibleScreenWidth) / 2;
      return Offset(
        (screenPosition.dx - offsetX) * scale,
        screenPosition.dy * scale,
      );
    }

    final scale = videoSize.width / screenSize.width;
    final visibleScreenHeight = videoSize.height / scale;
    final offsetY = (screenSize.height - visibleScreenHeight) / 2;
    return Offset(
      screenPosition.dx * scale,
      (screenPosition.dy - offsetY) * scale,
    );
  }

  static double mapScreenFontSizeToCoverVideo({
    required double fontSize,
    required Size screenSize,
    required Size videoSize,
  }) {
    if (screenSize.width <= 0 || videoSize.width <= 0) {
      return fontSize;
    }

    final screenAspect = screenSize.width / screenSize.height;
    final videoAspect = videoSize.width / videoSize.height;
    final scale = videoAspect > screenAspect
        ? videoSize.height / screenSize.height
        : videoSize.width / screenSize.width;
    return fontSize * scale;
  }

  /// Maps video pixels into screen space when media uses [BoxFit.cover].
  static Offset mapVideoPixelToCoverDisplay({
    required Offset videoPixelPosition,
    required Size videoPixelSize,
    required Size viewportSize,
  }) {
    if (viewportSize.width <= 0 ||
        viewportSize.height <= 0 ||
        videoPixelSize.width <= 0 ||
        videoPixelSize.height <= 0) {
      return videoPixelPosition;
    }

    final screenAspect = viewportSize.width / viewportSize.height;
    final videoAspect = videoPixelSize.width / videoPixelSize.height;

    if (videoAspect > screenAspect) {
      final scale = videoPixelSize.height / viewportSize.height;
      final visibleScreenWidth = videoPixelSize.width / scale;
      final offsetX = (viewportSize.width - visibleScreenWidth) / 2;
      return Offset(
        videoPixelPosition.dx / scale + offsetX,
        videoPixelPosition.dy / scale,
      );
    }

    final scale = videoPixelSize.width / viewportSize.width;
    final visibleScreenHeight = videoPixelSize.height / scale;
    final offsetY = (viewportSize.height - visibleScreenHeight) / 2;
    return Offset(
      videoPixelPosition.dx / scale,
      videoPixelPosition.dy / scale + offsetY,
    );
  }

  /// Maps recorded-video pixels into a [BoxFit.contain] display rect.
  static Offset mapVideoPixelToContainDisplay({
    required Offset videoPixelPosition,
    required Size videoPixelSize,
    required Rect displayRect,
  }) {
    if (videoPixelSize.width <= 0 || videoPixelSize.height <= 0) {
      return videoPixelPosition;
    }
    return Offset(
      displayRect.left +
          videoPixelPosition.dx * displayRect.width / videoPixelSize.width,
      displayRect.top +
          videoPixelPosition.dy * displayRect.height / videoPixelSize.height,
    );
  }

  /// Whether the clip was horizontally flipped after front-camera recording.
  static bool isHorizontallyFlippedVideoPath(String path) {
    return path.contains('rotated_video_');
  }

  /// Visible rect of [contentSize] with [BoxFit.cover] inside [viewportSize].
  static Rect coverVisibleRect({
    required Size viewportSize,
    required Size contentSize,
  }) {
    if (viewportSize.width <= 0 ||
        viewportSize.height <= 0 ||
        contentSize.width <= 0 ||
        contentSize.height <= 0) {
      return Offset.zero & viewportSize;
    }

    final viewportAspect = viewportSize.width / viewportSize.height;
    final contentAspect = contentSize.width / contentSize.height;

    if (contentAspect > viewportAspect) {
      final visibleH = viewportSize.height;
      final visibleW = viewportSize.height * contentAspect;
      return Rect.fromLTWH(
        (viewportSize.width - visibleW) / 2,
        0,
        visibleW,
        visibleH,
      );
    }

    final visibleW = viewportSize.width;
    final visibleH = viewportSize.width / contentAspect;
    return Rect.fromLTWH(
      0,
      (viewportSize.height - visibleH) / 2,
      visibleW,
      visibleH,
    );
  }

  /// Top-left in full-screen viewport → normalized 0–1 inside cover-visible media.
  static Offset normalizeTopLeftInCoverViewport({
    required Offset topLeftInViewport,
    required Size viewportSize,
    required Size contentSize,
  }) {
    final visible = coverVisibleRect(
      viewportSize: viewportSize,
      contentSize: contentSize,
    );
    if (visible.width <= 0 || visible.height <= 0) {
      return Offset.zero;
    }
    return Offset(
      ((topLeftInViewport.dx - visible.left) / visible.width).clamp(0.0, 1.0),
      ((topLeftInViewport.dy - visible.top) / visible.height).clamp(0.0, 1.0),
    );
  }

  /// Normalized 0–1 → top-left in video/content pixel space.
  static Offset denormalizeToContentPixels({
    required Offset normalized,
    required Size contentPixelSize,
  }) {
    return Offset(
      normalized.dx * contentPixelSize.width,
      normalized.dy * contentPixelSize.height,
    );
  }

  /// Resolves [overlayFontFamily] plus weight / style to a [TextStyle] for painting.
  static TextStyle buildGoogleTextStyle({
    required SocialOverlayFontFamily overlayFontFamily,
    required Color color,
    required double fontSize,
    required FontWeight fontWeight,
    required FontStyle fontStyle,
  }) {
    switch (overlayFontFamily) {
      case SocialOverlayFontFamily.poppins:
        return GoogleFonts.poppins(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontStyle: fontStyle,
        );
      case SocialOverlayFontFamily.dancingScript:
        return GoogleFonts.dancingScript(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontStyle: fontStyle,
        );
      case SocialOverlayFontFamily.oswald:
        return GoogleFonts.oswald(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontStyle: fontStyle,
        );
      case SocialOverlayFontFamily.playfairDisplay:
        return GoogleFonts.playfairDisplay(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontStyle: fontStyle,
        );
      case SocialOverlayFontFamily.raleway:
        return GoogleFonts.raleway(
          color: color,
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontStyle: fontStyle,
        );
    }
  }

  /// Same as [buildGoogleTextStyle] using this item’s color, weights, and family.
  TextStyle googleTextStyle(double fontSize) {
    return buildGoogleTextStyle(
      overlayFontFamily: overlayFontFamily,
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
    );
  }

  static SocialOverlayFontFamily _parseOverlayFontFamily(String? raw) {
    if (raw == null || raw.isEmpty) {
      return SocialOverlayFontFamily.poppins;
    }
    for (final v in SocialOverlayFontFamily.values) {
      if (v.name == raw) return v;
    }
    return SocialOverlayFontFamily.poppins;
  }

  /// Builds / updates normalized fields from a safe-area overlay position.
  SocialTextOverlayItem withNormalizedPlacement({
    required BuildContext context,
    required Size contentSize,
    Offset? topLeftInSafeArea,
  }) {
    final mq = MediaQuery.of(context);
    final safeTopLeft = topLeftInSafeArea ?? position;
    final fullTopLeft = Offset(safeTopLeft.dx, safeTopLeft.dy + mq.padding.top);
    final norm = normalizeTopLeftInCoverViewport(
      topLeftInViewport: fullTopLeft,
      viewportSize: mq.size,
      contentSize: contentSize,
    );
    return copyWith(
      position: safeTopLeft,
      normalizedX: norm.dx,
      normalizedY: norm.dy,
      referenceMediaAspect: contentSize.width / contentSize.height,
      originalCanvasSize: overlayCanvasSize(context),
    );
  }

  bool get hasNormalizedPlacement => normalizedX != null && normalizedY != null;

  /// Top-left of the overlay box in SafeArea-local coordinates when media uses
  /// [BoxFit.cover] in a [viewportSize] region (e.g. camera or create-post preview).
  static Offset coverDisplayTopLeftInSafeArea({
    required SocialTextOverlayItem overlay,
    required Size viewportSize,
    required Size contentPixelSize,
    EdgeInsets safeAreaPadding = EdgeInsets.zero,
  }) {
    if (contentPixelSize.width <= 0 || contentPixelSize.height <= 0) {
      return overlay.position;
    }

    final Offset videoPos;
    if (overlay.hasNormalizedPlacement) {
      videoPos = overlay.resolveVideoPixelPosition(contentPixelSize);
    } else {
      final source = overlay.originalCanvasSize ?? viewportSize;
      final fullTopLeft = Offset(
        overlay.position.dx + safeAreaPadding.left,
        overlay.position.dy + safeAreaPadding.top,
      );
      videoPos = mapScreenPositionToCoverVideo(
        screenPosition: fullTopLeft,
        screenSize: Size(
          source.width + safeAreaPadding.horizontal,
          source.height + safeAreaPadding.vertical,
        ),
        videoSize: contentPixelSize,
      );
    }

    final mapped = mapVideoPixelToCoverDisplay(
      videoPixelPosition: videoPos,
      videoPixelSize: contentPixelSize,
      viewportSize: viewportSize,
    );
    return Offset(
      mapped.dx - safeAreaPadding.left,
      mapped.dy - safeAreaPadding.top,
    );
  }

  Offset resolveVideoPixelPosition(Size videoPixelSize) {
    if (hasNormalizedPlacement) {
      return denormalizeToContentPixels(
        normalized: Offset(normalizedX!, normalizedY!),
        contentPixelSize: videoPixelSize,
      );
    }
    final source = originalCanvasSize ?? videoPixelSize;
    return mapScreenPositionToCoverVideo(
      screenPosition: position,
      screenSize: source,
      videoSize: videoPixelSize,
    );
  }

  SocialTextOverlayItem copyWith({
    String? id,
    String? text,
    Offset? position,
    Color? color,
    TextAlign? alignment,
    bool? hasBackground,
    double? fontSize,
    Color? backgroundColor,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    bool? isUppercase,
    SocialOverlayFontFamily? overlayFontFamily,
    Size? originalCanvasSize,
    double? normalizedX,
    double? normalizedY,
    double? referenceMediaAspect,
  }) {
    return SocialTextOverlayItem(
      id: id ?? this.id,
      text: text ?? this.text,
      position: position ?? this.position,
      color: color ?? this.color,
      alignment: alignment ?? this.alignment,
      hasBackground: hasBackground ?? this.hasBackground,
      fontSize: fontSize ?? this.fontSize,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      fontWeight: fontWeight ?? this.fontWeight,
      fontStyle: fontStyle ?? this.fontStyle,
      isUppercase: isUppercase ?? this.isUppercase,
      overlayFontFamily: overlayFontFamily ?? this.overlayFontFamily,
      originalCanvasSize: originalCanvasSize ?? this.originalCanvasSize,
      normalizedX: normalizedX ?? this.normalizedX,
      normalizedY: normalizedY ?? this.normalizedY,
      referenceMediaAspect: referenceMediaAspect ?? this.referenceMediaAspect,
    );
  }

  /// Convert to JSON for API storage (hex colors)
  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'textColor': '#${color.toARGB32().toRadixString(16).padLeft(8, '0')}',
      'alignment': alignment == TextAlign.left
          ? 'left'
          : alignment == TextAlign.right
          ? 'right'
          : 'center',
      'hasBackground': hasBackground,
      'fontSize': fontSize,
      'fontWeight': fontWeight == FontWeight.w700 ? 'bold' : 'normal',
      'fontStyle': fontStyle == FontStyle.italic ? 'italic' : 'normal',
      'isUppercase': isUppercase,
      'overlayFontFamily': overlayFontFamily.name,
      if (backgroundColor != null)
        'backgroundColor':
            '#${backgroundColor!.toARGB32().toRadixString(16).padLeft(8, '0')}',
    };
  }

  static SocialTextOverlayItem fromJson(Map<String, dynamic> json) {
    final textColor = _parseColor(json['textColor'] as String?) ?? Colors.white;
    final bgColor = _parseColor(json['backgroundColor'] as String?);
    return SocialTextOverlayItem(
      id:
          json['id'] as String? ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      text: json['text'] as String? ?? '',
      position: const Offset(24, 200),
      color: textColor,
      alignment: _parseAlignment(json['alignment'] as String?),
      hasBackground: json['hasBackground'] as bool? ?? false,
      fontSize: (json['fontSize'] as num?)?.toDouble() ?? 18,
      backgroundColor: bgColor,
      fontWeight: json['fontWeight'] == 'bold'
          ? FontWeight.w700
          : FontWeight.w500,
      fontStyle: json['fontStyle'] == 'italic'
          ? FontStyle.italic
          : FontStyle.normal,
      isUppercase: json['isUppercase'] as bool? ?? false,
      overlayFontFamily: _parseOverlayFontFamily(
        json['overlayFontFamily'] as String?,
      ),
    );
  }

  static Color? _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) return null;
    final h = hex.startsWith('#') ? hex.substring(1) : hex;
    if (h.length == 6) return Color(int.parse('FF$h', radix: 16));
    if (h.length == 8) return Color(int.parse(h, radix: 16));
    return null;
  }

  static TextAlign _parseAlignment(String? a) {
    switch (a?.toLowerCase()) {
      case 'left':
        return TextAlign.left;
      case 'right':
        return TextAlign.right;
      default:
        return TextAlign.center;
    }
  }
}
