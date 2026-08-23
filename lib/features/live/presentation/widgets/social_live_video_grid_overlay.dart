import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Grid overlay for live video view - matches Figma design
class SocialLiveVideoGridOverlay extends StatelessWidget {
  const SocialLiveVideoGridOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(painter: _LiveVideoGridPainter()),
    );
  }
}

class _LiveVideoGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 1.w
      ..style = PaintingStyle.stroke;

    final screenHeight = size.height;
    final screenWidth = size.width;

    // Vertical lines at 20% and 60% from left (matching Figma design)
    final verticalLine1 = screenWidth * 0.2;
    final verticalLine2 = screenWidth * 0.6;
    canvas.drawLine(
      Offset(verticalLine1, 0),
      Offset(verticalLine1, screenHeight),
      paint,
    );
    canvas.drawLine(
      Offset(verticalLine2, 0),
      Offset(verticalLine2, screenHeight),
      paint,
    );

    // Horizontal lines at approximately 30% and 65% (matching Figma design)
    // Based on Figma: 247px and 542px out of ~839px screen height
    final horizontalLine1 = screenHeight * 0.294; // ~247/839
    final horizontalLine2 = screenHeight * 0.646; // ~542/839
    canvas.drawLine(
      Offset(0, horizontalLine1),
      Offset(screenWidth, horizontalLine1),
      paint,
    );
    canvas.drawLine(
      Offset(0, horizontalLine2),
      Offset(screenWidth, horizontalLine2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
