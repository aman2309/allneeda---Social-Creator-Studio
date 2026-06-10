import 'package:flutter/material.dart';

/// Live with video controls (legacy stub - controls are now in SocialLiveWithVideoView)
class SocialLiveWithVideoControls extends StatelessWidget {
  const SocialLiveWithVideoControls({
    super.key,
    required this.titleController,
    required this.onRecordTap,
    required this.isRecording,
  });

  final TextEditingController titleController;
  final VoidCallback onRecordTap;
  final bool isRecording;

  @override
  Widget build(BuildContext context) {
    // Legacy controls are now implemented in `SocialLiveWithVideoView`.
    return const SizedBox.shrink();
  }
}
