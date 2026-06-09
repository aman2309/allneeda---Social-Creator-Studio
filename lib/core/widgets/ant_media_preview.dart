import 'package:flutter/material.dart';

import 'loaders/themed_loader.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

/// Displays Ant Media WebRTC stream using RTCVideoRenderer
class AntMediaPreview extends StatefulWidget {
  const AntMediaPreview({
    super.key,
    required this.mediaStream,
    this.objectFit = RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
  });

  final dynamic mediaStream;
  final RTCVideoViewObjectFit objectFit;

  @override
  State<AntMediaPreview> createState() => _AntMediaPreviewState();
}

class _AntMediaPreviewState extends State<AntMediaPreview> {
  RTCVideoRenderer? _renderer;

  @override
  void initState() {
    super.initState();
    _initRenderer();
  }

  Future<void> _initRenderer() async {
    _renderer = RTCVideoRenderer();
    await _renderer!.initialize();
    if (mounted && widget.mediaStream != null) {
      _renderer!.srcObject = widget.mediaStream;
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(AntMediaPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_renderer != null && widget.mediaStream != oldWidget.mediaStream) {
      _renderer!.srcObject = widget.mediaStream;
    }
  }

  @override
  void dispose() {
    _renderer?.srcObject = null;
    _renderer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_renderer == null) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: ThemedLoader(useLightColor: true),
        ),
      );
    }
    return RTCVideoView(_renderer!, objectFit: widget.objectFit);
  }
}
