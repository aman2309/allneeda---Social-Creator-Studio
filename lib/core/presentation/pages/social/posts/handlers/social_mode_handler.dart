import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/managers/social_camera_manager.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_live_streaming_manager.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/providers/social_create_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/bring_friends_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/live_options_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/restream_choice_bottom_sheet.dart'
    show LiveStreamChoice, RestreamChoiceBottomSheet;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/tag_business_bottom_sheet.dart';

/// Handler for mode switching and mode-specific operations
class SocialModeHandler {
  SocialModeHandler({
    required this.provider,
    required this.cameraManager,
    required this.liveStreamingManager,
  });

  final SocialCreateProvider provider;
  final SocialCameraManager cameraManager;
  final SocialLiveStreamingManager liveStreamingManager;

  /// Handle mode tap/selection
  Future<void> handleModeTap(
    BuildContext context,
    int index, {
    required VoidCallback onRecordingStop,
    required VoidCallback onVideoRecordingStop,
  }) async {
    final previousIndex = provider.selectedModeIndex;

    // Stop recording if active
    if (provider.isRecording) {
      onRecordingStop();
    }

    // Reset video recording state when switching away from video modes (0=60s, 1=15s, 4=Video)
    if (index != 0 && index != 1 && index != 4) {
      onVideoRecordingStop();
    }

    // Handle specific mode actions
    if (index == 6) {
      // Audio mode - navigate to audio record page
      if (context.mounted) {
        context.push(AppRoutes.socialAudioRecord);
      }
      return;
    }

    if (index == 2) {
      // Text mode - navigate to text post compose screen (Figma 12-37555)
      if (context.mounted) {
        context.push(AppRoutes.socialTextPostCompose);
      }
      return;
    }

    if (index == 5) {
      // Live mode - show options
      await _handleLiveMode(context);
      return;
    }

    if (index == 8) {
      // Tag Business mode
      if (context.mounted) {
        await TagBusinessBottomSheet.show(context);
      }
      return;
    }

    // Update mode index
    provider.setSelectedModeIndex(index);

    // Initialize/dispose camera based on mode (60s=0, 15s=1, Photo=3, Video=4)
    final bool needsCamera =
        index == 0 || index == 1 || index == 3 || index == 4;
    final bool hadCamera =
        previousIndex == 0 ||
        previousIndex == 1 ||
        previousIndex == 3 ||
        previousIndex == 4;

    if (needsCamera && !cameraManager.isCameraInitialized) {
      // Initialize camera for Photo or Video mode
      await cameraManager.initializeCamera();
    } else if (!needsCamera && hadCamera) {
      // Switching away from Photo/Video mode
      await cameraManager.disposeCamera();
    }

    // Reset live modes when switching to other modes
    if (index != 5) {
      provider.setLiveWithVideo(false);
      provider.setLiveWithAudio(false);
    }
  }

  /// Handle Live mode selection
  Future<void> _handleLiveMode(BuildContext context) async {
    if (!context.mounted) return;

    final option = await LiveOptionsBottomSheet.show(context);
    if (option == null) {
      provider.setSelectedModeIndex(3); // Reset to Photo
      return;
    }

    if (option == LiveOptionType.video) {
      await _handleLiveVideoMode(context);
    } else if (option == LiveOptionType.audio) {
      await _handleLiveAudioMode(context);
    } else {
      provider.setSelectedModeIndex(3); // Reset to Photo
    }
  }

  /// Handle Live Video mode setup
  Future<void> _handleLiveVideoMode(BuildContext context) async {
    // Check microphone permission (no request - use PermissionHelper)
    if (!context.mounted) return;
    final hasMic = await PermissionHelper.instance.checkForFeature(
      context,
      permission: Permission.microphone,
      featureName: 'live streaming',
    );
    if (!hasMic) return;

    // Ask if user wants to use Agora or Ant Media
    if (!context.mounted) return;

    final choice = await RestreamChoiceBottomSheet.show(context);
    if (choice == null) return; // User cancelled

    final useAntMedia = (choice == LiveStreamChoice.antMedia);
    provider.setUseAntMedia(useAntMedia);
    provider.setUseRestream(false); // No Restream anymore

    if (useAntMedia && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Connecting to Ant Media...'),
          duration: Duration(seconds: 1),
        ),
      );
    }

    // Set Live with Video mode
    provider.setLiveWithVideo(true);
    provider.setLiveWithAudio(false);
    provider.setSelectedModeIndex(5);
  }

  /// Handle Live Audio mode setup (Agora or Ant Media)
  Future<void> _handleLiveAudioMode(BuildContext context) async {
    // Check microphone permission (no request - use PermissionHelper)
    if (!context.mounted) return;
    final hasMic = await PermissionHelper.instance.checkForFeature(
      context,
      permission: Permission.microphone,
      featureName: 'audio live',
    );
    if (!hasMic) return;

    // Ask if user wants to use Agora or Ant Media (same as video)
    if (!context.mounted) return;

    final choice = await RestreamChoiceBottomSheet.show(context);
    if (choice == null) return; // User cancelled

    final useAntMedia = (choice == LiveStreamChoice.antMedia);
    provider.setUseAntMedia(useAntMedia);
    provider.setUseRestream(false);

    if (useAntMedia && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ant Media audio live ready'),
          duration: Duration(seconds: 1),
        ),
      );
    }

    // Set Live with Audio mode
    provider.setLiveWithAudio(true);
    provider.setLiveWithVideo(false);
    provider.setMicExpanded(true);
    provider.setSelectedModeIndex(5);
  }
}
