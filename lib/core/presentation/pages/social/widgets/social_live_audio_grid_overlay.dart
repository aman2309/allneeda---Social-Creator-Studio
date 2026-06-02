import 'package:flutter/material.dart';

/// Live audio grid overlay (stub implementation for legacy compatibility)
class SocialLiveAudioGridOverlay extends StatelessWidget {
  const SocialLiveAudioGridOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

class _LiveAudioGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
