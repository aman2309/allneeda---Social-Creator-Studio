import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';
import 'package:mr_amani_customer_app/core/utils/audio_post_utils.dart';
import 'package:path_provider/path_provider.dart';

/// Renders audio post background as a PNG (solid color + optional text), like text-post covers.
class AudioPostCoverGenerator {
  AudioPostCoverGenerator._();

  static const int coverWidth = 720;
  static const int coverHeight = 1280;

  /// Builds a local PNG with [audioBgHex] fill and optional [textOverlays].
  static Future<File?> generate({
    required String? audioBgHex,
    List<SocialTextOverlayItem> textOverlays = const [],
    Size? fallbackCanvas,
  }) async {
    final bgColor = AudioPostUtils.parseBackgroundColor(audioBgHex);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, coverWidth.toDouble(), coverHeight.toDouble()),
    );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, coverWidth.toDouble(), coverHeight.toDouble()),
      Paint()..color = bgColor,
    );

    final overlayCanvas =
        fallbackCanvas ?? Size(coverWidth.toDouble(), coverHeight.toDouble());
    for (final overlay in textOverlays) {
      final sourceCanvas = overlay.originalCanvasSize ?? overlayCanvas;
      final scaleX = coverWidth / sourceCanvas.width;
      final scaleY = coverHeight / sourceCanvas.height;
      final x = overlay.position.dx * scaleX;
      final y = overlay.position.dy * scaleY;
      final fontSize = overlay.fontSize * scaleX;
      final displayText = overlay.isUppercase
          ? overlay.text.toUpperCase()
          : overlay.text;

      final textPainter = TextPainter(
        text: TextSpan(
          text: displayText,
          style: overlay.googleTextStyle(fontSize),
        ),
        textAlign: overlay.alignment,
        textDirection: TextDirection.ltr,
      );

      textPainter.layout(maxWidth: coverWidth * 0.85);

      if (overlay.hasBackground) {
        final paddingX = 10 * scaleX;
        final paddingY = 6 * scaleY;
        final bgRect = Rect.fromLTWH(
          x - paddingX,
          y - paddingY,
          textPainter.width + paddingX * 2,
          textPainter.height + paddingY * 2,
        );
        final bgPaint = Paint()
          ..color =
              overlay.backgroundColor ?? Colors.black.withValues(alpha: 0.5);
        canvas.drawRRect(
          RRect.fromRectAndRadius(bgRect, Radius.circular(12 * scaleX)),
          bgPaint,
        );
      }

      textPainter.paint(canvas, Offset(x, y));
    }

    final picture = recorder.endRecording();
    final finalImage = await picture.toImage(coverWidth, coverHeight);
    final byteData = await finalImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    finalImage.dispose();
    picture.dispose();
    if (byteData == null) return null;

    final tempDir = await getTemporaryDirectory();
    final file = File(
      '${tempDir.path}/audio_cover_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(byteData.buffer.asUint8List());
    return file;
  }
}
