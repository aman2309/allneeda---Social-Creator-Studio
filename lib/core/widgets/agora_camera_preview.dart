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
          mirrorMode: VideoMirrorModeType.videoMirrorModeDisabled,
        ),
      ),
    );
  }
}
