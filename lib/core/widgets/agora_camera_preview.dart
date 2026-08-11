import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';

/// Widget to display Agora camera preview
class AgoraCameraPreview extends StatelessWidget {
  const AgoraCameraPreview({super.key, required this.rtcEngine});

  final RtcEngine? rtcEngine;

  @override
  Widget build(BuildContext context) {
    if (rtcEngine == null) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Text(
            'Camera not initialized',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return AgoraVideoView(
      controller: VideoViewController(
        rtcEngine: rtcEngine!,
        canvas: const VideoCanvas(
          uid: 0,
          renderMode: RenderModeType.renderModeHidden,
          // Auto mirrors the front camera for a natural "mirror" self-view
          // (and correctly leaves the back camera un-mirrored). This only
          // affects the host's own local rendering — the actual published
          // stream viewers receive is never mirrored by Agora regardless.
          mirrorMode: VideoMirrorModeType.videoMirrorModeAuto,
        ),
      ),
    );
  }
}
