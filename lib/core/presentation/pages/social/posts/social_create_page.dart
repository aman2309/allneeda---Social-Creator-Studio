import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:mr_amani_customer_app/core/localization/app_localizations.dart';
import 'package:mr_amani_customer_app/core/navigation/app_routes.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/handlers/social_mode_handler.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/managers/social_camera_manager.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_live_streaming_manager.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/comment_manager.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/managers/social_recording_manager.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/models/social_create_models.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/providers/social_create_provider.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/social_camera_text_editor_page.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_camera_background.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/social_live_video_controls.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/social_live_with_audio_view.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/social_live_with_video_view.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_mode_selector.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_music_pill.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_right_toolbar.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_templates_view.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_main_tab_bar.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_filter_row.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_gallery_picker_button.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/services/social_filter_service.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_editor.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_text_overlay_item.dart';
import 'package:mr_amani_customer_app/features/user_profile/presentation/providers/profile_provider.dart';
import 'package:mr_amani_customer_app/core/constants/deepar_effects.dart';
import 'package:mr_amani_customer_app/core/services/deepar_service.dart';
import 'package:mr_amani_customer_app/core/utils/ar_session_support.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/features/live/domain/repositories/live_streaming_repository.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_status.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_end_reason.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/host_live_lifecycle_coordinator.dart';
import 'package:mr_amani_customer_app/core/services/global_feed_playback.dart';
import 'package:mr_amani_customer_app/core/network/api_client.dart';
import 'package:mr_amani_customer_app/core/network/api_endpoints.dart';
import 'package:mr_amani_customer_app/core/themes/app_colors.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/core/widgets/agora_camera_preview.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_image_bottom_sheet.dart'
    show SelectedImage, SelectedVideo;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/ar_objects_bottom_sheet.dart'
    show ArObjectItem;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/add_song_bottom_sheet.dart'
    show AddSongBottomSheet, Song;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/bring_friends_v2_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/effects_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/share/live_share_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/live_goal_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/live_options_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/restream_choice_bottom_sheet.dart'
    show LiveStreamChoice, RestreamChoiceBottomSheet;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/tag_business_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/widgets/deepar_camera_widget.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/widgets/social_ar_camera_view.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/live_platform_bottom_sheet.dart';
import 'package:mr_amani_customer_app/features/live/presentation/providers/social_media_live_provider.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/controller/challenge_controller.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/challenge_home_view.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/group/group_screen.dart';
import 'package:mr_amani_customer_app/features/challenges/presentation/view/challenges/widgets/vs_challenge_bottom_sheet.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../../../services/permission_helper.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:mr_amani_customer_app/features/live/presentation/widgets/bottom_sheets/live_settings_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/utils/app_snackbar.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/features/live/domain/entities/live_session_summary_data.dart'
    as summary_data;
import 'package:mr_amani_customer_app/features/live/presentation/widgets/live_end_dialogs.dart';

import '../../../../services/restream_service.dart';
import '../../../../widgets/bottom_sheets/bring_friends_bottom_sheet.dart';

/// Social media content creation page
class SocialCreatePage extends StatefulWidget {
  const SocialCreatePage({super.key, this.extra});

  final Map<String, dynamic>? extra;

  @override
  State<SocialCreatePage> createState() => _SocialCreatePageState();
}

// Note: This page has been modularized. The main page now uses:
// - SocialCreateProvider for state management
// - SocialCameraManager for camera operations
// - SocialRecordingManager for recording operations
// - SocialLiveStreamingManager for live streaming
// - SocialModeHandler for mode switching
// - Extracted widgets for UI components

class _SocialCreatePageState extends State<SocialCreatePage>
    with WidgetsBindingObserver {
  late final SocialCreateProvider _provider;
  late final SocialCameraManager _cameraManager;
  late final SocialRecordingManager _recordingManager;
  late final SocialLiveStreamingManager _liveStreamingManager;
  late final SocialModeHandler _modeHandler;

  final GlobalKey _previewKey = GlobalKey();
  final GlobalKey<SocialArCameraViewState> _arCameraViewKey =
      GlobalKey<SocialArCameraViewState>();

  Widget _buildFilterPreviewImage(FilterItem filter) {
    if (filter.imagePath.isEmpty) {
      return Icon(
        filter.type == FilterType.arObject
            ? Icons.view_in_ar
            : Icons.auto_awesome,
        color: Colors.black,
        size: 32.w,
      );
    }

    if (filter.imagePath.startsWith('http')) {
      return Image.network(
        filter.imagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Icon(
          filter.type == FilterType.arObject
              ? Icons.view_in_ar
              : Icons.auto_awesome,
          color: Colors.black,
          size: 32.w,
        ),
      );
    }

    return Image.asset(
      filter.imagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Icon(
        filter.type == FilterType.arObject
            ? Icons.view_in_ar
            : Icons.auto_awesome,
        color: Colors.black,
        size: 32.w,
      ),
    );
  }

  /// Small helper that builds an icon-with-label used in the Live tab UI.
  Widget liveIconButton(String imageUrl, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap ?? () {},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 48.w,
            height: 48.w,
            child: Center(
              child: imageUrl.toLowerCase().endsWith('.svg')
                  ? SvgPicture.asset(
                      imageUrl,
                      width: 28.w,
                      height: 28.w,
                      fit: BoxFit.contain,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                      placeholderBuilder: (context) => Icon(
                        Icons.help_outline,
                        color: Colors.white,
                        size: 24.w,
                      ),
                    )
                  : Image.asset(
                      imageUrl,
                      width: 28.w,
                      height: 28.w,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.help_outline,
                        color: Colors.white,
                        size: 24.w,
                      ),
                    ),
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Snap handled by PageView; helper removed.

  // DeepAR integration for AR effects
  final DeepARService _deepARService = DeepARService.instance;
  bool _isDeepARInitialized = false;
  bool _navigationExtrasProcessed = false;

  // Filter service for loading all filters
  final SocialFilterService _filterService = SocialFilterService.instance;
  List<FilterItem> _allFilters = [];
  bool _isLoadingFilters = false;

  // Paged filter selector (swipe by filter, snap by filter)
  late final PageController _filterPageController;
  int _currentFilterIndex = 0;
  final bool _isScrollingFilters = false;
  bool _isApplyingFilterFromScroll = false;
  Timer? _filterPageDebounce;

  // Live Streaming service listener
  final LiveStreamingRepository _liveStreamingService =
      sl<LiveStreamingRepository>();

  // Restream service
  final RestreamService _restreamService = RestreamService.instance;

  // Ant Media service (replaces Restream)

  /// Ant Media room ID for the current conference session.
  String? _currentAntMediaRoomId;

  /// True after connection failed - user must tap Go Live to retry
  bool _antMediaConnectionFailed = false;

  /// Prevents overlapping end-live / download flows from power or close taps.
  bool _isEndingLive = false;

  /// Inbox invitations open co-hosts in this page, using the singleton live
  /// streaming service rather than LiveViewerRtcController.
  bool _isCohostSession = false;
  bool _cohostTerminalCleanupStarted = false;
  SocialMediaLiveProvider? _liveSessionProvider;
  StreamSubscription<String>? _cohostRemovedSub;

  /// Single decision-maker for host-side background-timeout /
  /// connectivity-timeout termination. See its doc comment: this is a
  /// best-effort mechanism for while the app process is still alive — the
  /// authoritative fix for a genuinely disappeared host process is the
  /// backend presence TTL (LIVE_LIFECYCLE_BACKEND_REQUIREMENTS.md), not
  /// this coordinator.
  late final HostLiveLifecycleCoordinator _hostLifecycleCoordinator;

  // Visual selection for Live sub-tabs: 0 = video, 1 = audio.
  int _liveVisualSelectedIndex = 0;

  /// True when switching between camera and AR mode (dispose/reinit).
  bool _isCameraSwitching = false;
  Timer? _cameraSwitchingSafetyTimer;
  bool _filterSwitchInProgress = false;
  int _deepARSession = 0;

  /// Deferred AR view: when true, build SocialArCameraView. Kept false briefly after
  /// entering AR to allow native camera to fully release before ARView is created.
  bool _arViewReady = false;

  // AR object scale button for +/- controls in AR mode.
  Widget _buildArScaleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.white70, width: 1),
        ),
        child: Icon(icon, color: Colors.white, size: 22.w),
      ),
    );
  }

  // Asset paths

  static const String _backgroundImagePath =
      'assets/images/social/social_create_background.webp';
  static const String _videoBackgroundImagePath =
      'assets/images/social/social_create_video_background.webp';
  static const String _liveVideoBackgroundPath =
      'assets/images/social/live_video_background.webp';

  // Try AR tutorial state - shown once per session when entering AR mode
  bool _showArTutorial = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(GlobalFeedPlayback.suspendHomeFeed());

    // Initialize managers and provider
    _cameraManager = SocialCameraManager();
    _recordingManager = SocialRecordingManager(_cameraManager);
    _liveStreamingManager = SocialLiveStreamingManager(sl<CommentManager>());
    _hostLifecycleCoordinator = HostLiveLifecycleCoordinator(
      endLiveSession: _endLiveSessionFromCoordinator,
    );
    _provider = SocialCreateProvider();
    _modeHandler = SocialModeHandler(
      provider: _provider,
      cameraManager: _cameraManager,
      liveStreamingManager: _liveStreamingManager,
    );

    // Filters page controller: snap by filter
    _filterPageController = PageController(viewportFraction: 0.24);

    // Listen to provider state changes to rebuild UI
    _provider.addListener(_onProviderUpdate);

    // Listen to camera manager state changes
    _cameraManager.addListener(_onCameraUpdate);

    // Check camera permission and initialize camera for default Photo mode
    _initializeCamera();

    // Listen to live streaming service changes
    _liveStreamingService.addListener(_onLiveStreamingUpdate);

    // Load all filters on init
    _loadAllFilters();

    // Initialize Agora early if we're about to enter live video mode (with camera preview)
    // Live with Audio does not need video preview
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_provider.isLiveWithVideo && !_liveStreamingService.isInitialized) {
        if (!mounted) return;
        final hasCameraAndMic = await PermissionHelper.instance
            .checkCameraAndMicForFeature(
              context,
              featureName: 'live streaming',
            );
        if (!hasCameraAndMic || !mounted) return;
        debugPrint('Initializing Agora early for live video preview...');
        try {
          await _liveStreamingService.initialize();
          await _liveStreamingService.ensureVideoPreview(
            useFrontCamera: _provider.liveUseFrontCamera,
          );
          debugPrint('Agora initialized with video preview for live video');
        } catch (e) {
          debugPrint('Failed to initialize Agora early: $e');
        }
      }
    });
  }

  /// Process extra parameters passed from navigation
  void _processNavigationExtras() {
    if (_navigationExtrasProcessed) return; // Prevent multiple processing

    final extra = widget.extra;
    print('=== PROCESSING NAVIGATION EXTRAS ===');
    print('Extra data: $extra');
    _navigationExtrasProcessed = true;

    if (extra != null) {
      // Set post mode if provided
      final postMode = extra['postMode'] as SocialPostMode?;
      if (postMode != null) {
        print('Setting post mode: $postMode');
        _provider.setPostMode(postMode);
      }

      // Set initial effect if provided
      final initialEffect = extra['initialEffect'] as EffectItem?;
      if (initialEffect != null) {
        print(
          'Setting initial effect: ${initialEffect.id} - ${initialEffect.name}',
        );
        _provider.setSelectedEffect(initialEffect);
      }

      // Check if this is cohost mode (joined live as cohost from inbox)
      final cohost = extra['cohost'] as bool? ?? false;
      final isAudioOnly = extra['isAudioOnly'] as bool? ?? true;
      final isAntMediaCohost = extra['isAntMedia'] as bool? ?? false;
      if (cohost) {
        _isCohostSession = true;
        print(
          'Cohost mode: isAudioOnly=$isAudioOnly, isAntMedia=$isAntMediaCohost',
        );
        _provider.setMainTabIndex(3); // Live tab
        _provider.setSelectedModeIndex(5); // Live mode
        if (isAudioOnly) {
          _provider.setLiveWithAudio(true);
          _provider.setLiveWithVideo(false);
        } else {
          _provider.setLiveWithVideo(true);
          _provider.setLiveWithAudio(false);
        }

        // Agora co-host: already in channel
        _provider.setRecording(true);
        _provider.setStartingLive(false);
      }

      // Pre-select music when navigating from a post with music (e.g. tap on music disc)
      final selectedSong = extra['selectedSong'] as Song?;
      if (selectedSong != null) {
        _provider.setSelectedSong(selectedSong);
      }
    }
    print('=== NAVIGATION EXTRAS PROCESSED ===');
  }

  Future<void> _initializeCamera({
    CameraLensDirection preferredLensDirection = CameraLensDirection.back,
    bool force = false,
  }) async {
    if (!mounted) return;

    // Small delay to allow route transition to complete and prevent CameraX
    // "Observer.onChanged was null" assertion error on some Android devices.
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    final hasPermission = await _cameraManager.checkCameraPermission(context);
    if (hasPermission) {
      await _cameraManager.initializeCamera(
        force: force,
        preferredLensDirection: preferredLensDirection,
      );
    }
  }

  Future<void> _disposeDeepARCamera() async {
    if (!_isDeepARInitialized && !_deepARService.isInitialized) return;
    await _deepARService.dispose();
    if (mounted) {
      setState(() => _isDeepARInitialized = false);
    } else {
      _isDeepARInitialized = false;
    }
  }

  Future<void> _releaseNormalCameraForExclusivePreview() async {
    if (!_cameraManager.isCameraInitialized &&
        _cameraManager.cameraController == null) {
      return;
    }
    await _cameraManager.disposeCamera();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  /// Re-initialize camera when exiting AR/DeepAR mode.
  Future<void> _maybeReinitCameraAfterArMode({bool force = false}) async {
    _arViewReady = false;
    if (_provider.useDeepARCamera || _provider.isArModeActive) return;

    final hasUsableController =
        _cameraManager.cameraController != null &&
        (_cameraManager.cameraController?.value.isInitialized ?? false);
    final shouldReinitialize =
        force || !_cameraManager.isCameraInitialized || !hasUsableController;

    if (!shouldReinitialize) return;

    if (mounted) setState(() => _isCameraSwitching = true);
    try {
      // After filter/AR flows the old native camera surface can be stale, so
      // recreate the controller instead of trusting the previous instance.
      await _initializeCamera(
        preferredLensDirection: CameraLensDirection.front,
        force: force,
      );
    } finally {
      if (mounted) setState(() => _isCameraSwitching = false);
    }
  }

  Future<void> _runWithCameraSwitchingOverlay(
    Future<void> Function() action,
  ) async {
    _cameraSwitchingSafetyTimer?.cancel();
    if (mounted) setState(() => _isCameraSwitching = true);
    _cameraSwitchingSafetyTimer = Timer(const Duration(seconds: 12), () {
      if (mounted && _isCameraSwitching) {
        debugPrint(
          'Camera switching overlay timed out — clearing stuck loader',
        );
        setState(() => _isCameraSwitching = false);
      }
    });
    try {
      await action();
    } finally {
      _cameraSwitchingSafetyTimer?.cancel();
      if (mounted) setState(() => _isCameraSwitching = false);
    }
  }

  /// Swaps DeepAR mask without tearing down the camera (filter carousel swipe).
  Future<void> _switchDeepAREffect(EffectItem effect) async {
    if (_provider.selectedEffect?.id == effect.id &&
        _deepARService.currentEffect == effect.id) {
      return;
    }
    _provider.setSelectedEffect(effect);
    if (!_deepARService.isInitialized || _deepARService.isDisposing) {
      await _activateDeepAREffect(effect);
      return;
    }
    await _deepARService.loadEffect(effect.id);
  }

  Future<void> _activateDeepAREffect(EffectItem effect) async {
    if (!mounted) return;

    if (_provider.useDeepARCamera &&
        _deepARService.isInitialized &&
        !_deepARService.isDisposing) {
      await _switchDeepAREffect(effect);
      return;
    }

    await _runWithCameraSwitchingOverlay(() async {
      _arViewReady = false;
      _isDeepARInitialized = false;

      if (_provider.isArModeActive) {
        _provider.setArModeActive(false);
        await Future.delayed(const Duration(milliseconds: 350));
      }

      await _disposeDeepARCamera();
      await _releaseNormalCameraForExclusivePreview();

      if (!mounted) return;

      _deepARSession++;
      _provider.setSelectedEffect(effect);
      _provider.setUseDeepARCamera(true);
    });
  }

  void _onDeepARCameraReady() {
    _isDeepARInitialized = true;
    _cameraSwitchingSafetyTimer?.cancel();
    if (mounted && _isCameraSwitching) {
      setState(() => _isCameraSwitching = false);
    }
  }

  Future<void> _showDeepARCaptureError(String message) async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _scheduleArViewReady() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted && _provider.isArModeActive) {
          setState(() => _arViewReady = true);
        }
      });
    });
  }

  /// Switches UI to AR object mode before releasing the Flutter camera (avoids disposed preview crash).
  Future<void> _beginArObjectMode({ArObjectItem? arObject}) async {
    if (!mounted) return;
    if (!ArSessionSupport.canTryArObjectMode) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'AR objects need Google ARCore on this device. Use face filters instead.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      await _exitArObjectMode(restoreCamera: true);
      return;
    }

    _arViewReady = false;
    _provider.setArModeActive(true);
    _provider.setPostMode(SocialPostMode.ar);
    _provider.setSelectedEffect(null);
    _provider.setUseDeepARCamera(false);
    _provider.setSelectedModeIndex(3);
    if (arObject != null) {
      _provider.setSelectedArObject(arObject);
    }
    setState(() => _isCameraSwitching = true);

    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;

    await _disposeDeepARCamera();
    await _releaseNormalCameraForExclusivePreview();
    if (!mounted) return;

    setState(() => _isCameraSwitching = false);
    _scheduleArViewReady();
  }

  Future<void> _onArObjectModeFailed() async {
    ArSessionSupport.markUnavailable();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'AR camera is not available on this device. Install ARCore or use face filters.',
        ),
        backgroundColor: Colors.red,
      ),
    );
    await _exitArObjectMode(restoreCamera: true);
  }

  Future<void> _exitArObjectMode({required bool restoreCamera}) async {
    _arViewReady = false;
    _provider.setArModeActive(false);
    _provider.setSelectedArObject(null);
    _provider.setUseDeepARCamera(false);
    if (mounted) setState(() {});
    if (restoreCamera) {
      await _maybeReinitCameraAfterArMode(force: true);
    }
  }

  Future<void> _releaseDeepARBeforeLeavingCapture() async {
    if (_deepARService.isInitialized || _isDeepARInitialized) {
      await _disposeDeepARCamera();
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
  }

  /// Start live flow based on currently selected sub-tab (Video / Audio).
  /// Direct Agora flow only (Ant Media & Restream removed).
  Future<void> _startLiveForSelectedTab({bool? forceVideo}) async {
    try {
      debugPrint(
        '🎥 _startLiveForSelectedTab() called | forceVideo: $forceVideo',
      );

      final bool useVideo = forceVideo ?? _provider.isLiveWithVideo;
      final bool useAudio =
          !useVideo && (forceVideo == false || _provider.isLiveWithAudio);

      debugPrint(
        '🎯 Live Selection => useVideo: $useVideo | useAudio: $useAudio',
      );

      if (!mounted) {
        debugPrint('❌ Widget not mounted. Aborting live start.');
        return;
      }

      /// Camera + Microphone Permission Check
      debugPrint('🔐 Checking camera & microphone permissions...');

      final bool hasPermission = await PermissionHelper.instance
          .checkCameraAndMicForFeature(context, featureName: 'live streaming');

      debugPrint('🔐 Permission Result => $hasPermission');

      if (!hasPermission) {
        debugPrint('❌ Required permissions denied.');
        return;
      }

      /// VIDEO LIVE FLOW
      if (useVideo) {
        debugPrint('📹 Starting VIDEO live streaming flow (Agora)...');

        _provider.setUseAntMedia(false);
        _provider.setUseRestream(false);
        _restreamService.clear();

        _provider.setLiveWithVideo(true);
        _provider.setLiveWithAudio(false);

        debugPrint(
          '✅ Provider Updated => '
          'Video: ${_provider.isLiveWithVideo}, '
          'Audio: ${_provider.isLiveWithAudio}',
        );

        await _startLiveStreaming();

        debugPrint('🚀 Video live streaming launched successfully.');
        return;
      }

      /// AUDIO LIVE FLOW
      if (useAudio) {
        debugPrint('🎙️ Starting AUDIO live streaming flow (Agora)...');

        _provider.setUseAntMedia(false);
        _provider.setUseRestream(false);

        _provider.setLiveWithAudio(true);
        _provider.setLiveWithVideo(false);

        debugPrint(
          '✅ Provider Updated => '
          'Video: ${_provider.isLiveWithVideo}, '
          'Audio: ${_provider.isLiveWithAudio}',
        );

        await _startAudioLiveStreaming();

        debugPrint('🚀 Audio live streaming launched successfully.');
        return;
      }

      debugPrint(
        '⚠️ No valid live mode selected. '
        'Video: $useVideo | Audio: $useAudio',
      );
    } catch (e, stackTrace) {
      debugPrint('❌ Error while starting live stream: $e');
      debugPrint('📌 StackTrace: $stackTrace');
    }
  }

  void _onLiveStreamingUpdate() {
    if (_liveStreamingService.isStreaming) {
      WakelockPlus.enable();
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _onProviderUpdate() {
    // Debug provider state to help diagnose snapping loops
    debugPrint(
      '[_onProviderUpdate] selectedEffect=${_provider.selectedEffect?.id} selectedArObject=${_provider.selectedArObject?.id} isCaptured=${_provider.isCaptured}',
    );

    // Handle wakelock for live streaming
    if (_provider.isRecording || _provider.isStartingLive) {
      WakelockPlus.enable();
    }

    // Avoid rebuilding the entire UI while we're actively applying a filter
    // as a result of page scroll (prevents snapping loops).
    if (_isApplyingFilterFromScroll) return;
    if (mounted) {
      setState(() {});
    }
  }

  void _onCameraUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _applySelectedEffect(EffectItem effect) async {
    debugPrint('_applySelectedEffect: id=${effect.id}');

    // Mirror logic from _handleFilterTap for effects
    if (effect.id == 'none') {
      _provider.setSelectedEffect(null);
      _provider.setUseDeepARCamera(false);
      _provider.setArModeActive(false);
      await _disposeDeepARCamera();
      await _maybeReinitCameraAfterArMode(force: true);
      return;
    }

    // if (effect.id == 'emotions' || effect.id == 'vote' || effect.id == 'ar') {
    if (effect.id == 'emotions') {
      // For these special ids, just set provider selection and navigate if needed
      _provider.setSelectedEffect(effect);
      _provider.setUseDeepARCamera(false);
      _provider.setArModeActive(false);
      await _disposeDeepARCamera();
      // Ensure capture UI remains visible / reset any captured state so user can continue
      _provider.setCaptured(false);
      _provider.setRecording(false);
      _provider.setRecordingDuration(Duration.zero);
      if (effect.id == 'emotions') {
        _provider.setPostMode(SocialPostMode.emotions);
        await _maybeReinitCameraAfterArMode(force: true);
        if (mounted) context.push(AppRoutes.socialEmotions);
      } else if (effect.id == 'vote') {
        _provider.setPostMode(SocialPostMode.vote);
      }
      // } else if (effect.id == 'ar') {
      //   await _beginArObjectMode();
      // }
      return;
    }

    // Default: DeepAR effect
    await _activateDeepAREffect(effect);
  }

  Future<void> _loadAllFilters() async {
    setState(() {
      _isLoadingFilters = true;
    });

    try {
      final filters = await _filterService.getAllFilters();
      if (mounted) {
        // Deduplicate filters by id to remove duplicates
        final seen = <String>{};
        final uniqueFilters = <FilterItem>[];
        for (final f in filters) {
          if (f.id.isEmpty) continue;
          if (seen.add(f.id)) {
            uniqueFilters.add(f);
          }
        }

        // setState(() {
        //   _allFilters = uniqueFilters;
        //   _isLoadingFilters = false;
        // });
        setState(() {
          _allFilters = uniqueFilters
              .where(
                (f) =>
                    f.id != 'vote' && // vote quick-filter hidden
                    f.id !=
                        'ar', // AR / star quick-filter hidden (re-enable later)
              )
              .toList();
          _isLoadingFilters = false;
        });

        // Sync PageController to currently selected filter after filters load
        // Only sync if user is not actively scrolling
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _allFilters.isEmpty || _isScrollingFilters) return;

          final selectedFilterId = _provider.isArModeActive
              ? _provider.selectedArObject?.id
              : _provider.selectedEffect?.id;

          if (selectedFilterId != null) {
            try {
              final index = _allFilters.indexWhere(
                (f) => f.id == selectedFilterId,
              );
              if (index >= 0 &&
                  index < _allFilters.length &&
                  index != _currentFilterIndex) {
                _currentFilterIndex = index;
                if (_filterPageController.hasClients) {
                  _filterPageController.jumpToPage(index);
                }
              }
            } catch (_) {
              // Filter not found, keep at index 0 (none/capture)
            }
          } else {
            // No filter selected, go to index 0 (none/capture) only if not already there
            if (_currentFilterIndex != 0) {
              _currentFilterIndex = 0;
              if (_filterPageController.hasClients) {
                _filterPageController.jumpToPage(0);
              }
            }
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading filters: $e');
      if (mounted) {
        setState(() {
          _isLoadingFilters = false;
        });
      }
    }
  }

  Future<void> _handleFilterTap(
    FilterItem filter, {
    bool fromScroll = false,
  }) async {
    debugPrint(
      'handleFilterTap start: id=${filter.id}, fromScroll=$fromScroll',
    );
    final currentFilterId = _provider.isArModeActive
        ? _provider.selectedArObject?.id
        : _provider.selectedEffect?.id;

    if (currentFilterId == filter.id) {
      debugPrint('handleFilterTap skipped (same filter): ${filter.id}');
      return;
    }

    if (_filterSwitchInProgress) {
      debugPrint('handleFilterTap skipped (switch in progress)');
      return;
    }
    _filterSwitchInProgress = true;
    try {
      await _handleFilterTapImpl(filter, fromScroll: fromScroll);
    } finally {
      _filterSwitchInProgress = false;
    }
  }

  Future<void> _handleFilterTapImpl(
    FilterItem filter, {
    bool fromScroll = false,
  }) async {
    if (filter.type == FilterType.arObject) {
      // Handle AR object selection - show loader, release camera, then show AR inline
      final objectUrl = filter.arObjectUrl ?? '';
      if (objectUrl.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'AR object URL is missing. Please try another object.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final arObject = ArObjectItem(
        id: filter.id,
        name: filter.name,
        image: filter.imagePath,
        categoryId: 0,
        objectUrl: objectUrl,
      );

      await _beginArObjectMode(arObject: arObject);
    } else {
      // Handle effect selection
      final effect = EffectItem(
        id: filter.id,
        name: filter.name,
        imagePath: filter.imagePath,
        backgroundColor: filter.backgroundColor,
      );

      if (filter.id == 'none') {
        _provider.setSelectedEffect(null);
        _provider.setUseDeepARCamera(false);
        _provider.setArModeActive(false);
        await _disposeDeepARCamera();
        await _maybeReinitCameraAfterArMode(force: true);
      } else if (filter.id == 'emotions') {
        // Emotion flow: always navigate to emotions page (text/face input), never capture from camera
        _provider.setSelectedEffect(effect);
        _provider.setUseDeepARCamera(false);
        _provider.setArModeActive(false);
        _provider.setPostMode(SocialPostMode.emotions);
        await _disposeDeepARCamera();
        await _maybeReinitCameraAfterArMode(force: true);
        if (mounted) context.push(AppRoutes.socialEmotions);
      } else if (filter.id == 'vote') {
        // if (fromScroll) {
        //   _provider.setSelectedEffect(effect);
        //   _provider.setUseDeepARCamera(false);
        //   _provider.setArModeActive(false);
        //   await _maybeReinitCameraAfterArMode();
        // } else {
        //   _provider.setPostMode(SocialPostMode.vote);
        //   _provider.setSelectedEffect(effect);
        //   _provider.setUseDeepARCamera(false);
        //   _provider.setArModeActive(false);
        //   await _maybeReinitCameraAfterArMode();
        // }
        return; // ignore vote completely
        // AR quick-filter (3rd star button) — re-enable when adding back to carousel.
        // } else if (filter.id == 'ar') {
        //   if (fromScroll) {
        //     _provider.setSelectedEffect(effect);
        //     _provider.setUseDeepARCamera(false);
        //     _provider.setArModeActive(false);
        //     await _disposeDeepARCamera();
        //     await _maybeReinitCameraAfterArMode(force: true);
        //   } else {
        //     await _beginArObjectMode();
        //   }
      } else if (DeepAREffects.isSdkEffect(filter.id)) {
        if (_provider.useDeepARCamera &&
            _deepARService.isInitialized &&
            !_deepARService.isDisposing) {
          await _switchDeepAREffect(effect);
        } else {
          await _activateDeepAREffect(effect);
        }
      }
    }
  }

  // Future<void> _onGoalTap() async {
  //   if (!_liveStreamingService.isStreaming) return;
  //
  //   await LiveGoalBottomSheet.show(
  //     context,
  //     liveId: _liveStreamingService.currentLiveId.toString(),
  //   );
  // }

  Future<void> _onGoalTap() async {
    if (!_liveStreamingService.isStreaming) {
      debugPrint("❌ Live is not streaming");
      return;
    }

    final liveMongoId = _liveStreamingService.currentLiveMongoId;

    debugPrint("========== GOAL TAP ==========");
    debugPrint("currentLiveId      : ${_liveStreamingService.currentLiveId}");
    debugPrint("currentLiveMongoId : $liveMongoId");
    debugPrint("isStreaming        : ${_liveStreamingService.isStreaming}");
    debugPrint("==============================");

    if (liveMongoId == null || liveMongoId.toString().isEmpty) {
      debugPrint("❌ currentLiveMongoId is NULL or EMPTY");
      return;
    }

    try {
      await LiveGoalBottomSheet.show(
        context,
        liveId: liveMongoId.toString(), // ✅ Mongo ID pass
      );

      debugPrint("✅ LiveGoalBottomSheet opened successfully");
    } catch (e, stackTrace) {
      debugPrint("❌ LiveGoalBottomSheet Crash: $e");
      debugPrint(stackTrace.toString());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Gate on !_isCohostSession: this page is reused for an invited
    // co-host's session (see _isCohostSession doc comment above), and a
    // co-host force-kill/background must never end the whole Live - only
    // the actual host's own broadcast should ever reach
    // _hostLifecycleCoordinator / _endLiveSessionFromCoordinator. Without
    // this check, a co-host backgrounding their app for
    // hostBackgroundGracePeriod (or the pre-existing `detached` handling
    // this replaces) would incorrectly DELETE the shared Live.
    final isHostLive =
        !_isCohostSession &&
        (_provider.isRecording || _liveStreamingService.isStreaming);
    _hostLifecycleCoordinator.onAppLifecycleStateChanged(
      state,
      isHostLive: isHostLive,
    );

    // Suspend/resume non-essential background polling (audience count,
    // session reconciliation) while backgrounded - targets the
    // previously-profiled elevated background CPU, not the termination
    // decision above.
    if (isHostLive) {
      if (state == AppLifecycleState.paused ||
          state == AppLifecycleState.inactive) {
        _liveStreamingService.pauseBackgroundWork();
        _liveSessionProvider?.pauseReconciliation();
      } else if (state == AppLifecycleState.resumed) {
        _liveStreamingService.resumeBackgroundWork();
        _liveSessionProvider?.resumeReconciliation();
      }
    }
  }

  /// The single callback the host lifecycle coordinator invokes to
  /// actually terminate the Live - kept here (rather than inline) so it's
  /// one obvious place mapping "how do we currently know if the host is
  /// recording" to whichever teardown path applies, exactly mirroring what
  /// the removed dual-path `detached` handler used to do inline.
  Future<void> _endLiveSessionFromCoordinator(LiveEndReason reason) async {
    debugPrint('[LIVE_LIFECYCLE][COORDINATOR_TRIGGERED] reason=$reason');
    if (_provider.isRecording) {
      await _stopLiveStreaming(reason: reason);
    } else if (_liveStreamingService.isStreaming) {
      await _liveStreamingManager.stopLiveStreaming(reason: reason);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Process navigation extras when dependencies change (including initial setup)
    _processNavigationExtras();
    _liveSessionProvider ??= context.read<SocialMediaLiveProvider>()
      ..addListener(_onLiveSessionProviderUpdate);
    _cohostRemovedSub ??= _liveSessionProvider?.onRemoved.listen(
      _onCohostRemoved,
    );
  }

  void _onCohostRemoved(String removedUserId) {
    if (!_isCohostSession || _cohostTerminalCleanupStarted || !mounted) return;

    final profile = context.read<ProfileProvider>().userProfile;
    final selfIds = <String>{
      if (profile?.id.isNotEmpty == true) profile!.id,
      if (profile != null) profile.userId.toString(),
    };
    if (!selfIds.contains(removedUserId)) return;

    _cohostTerminalCleanupStarted = true;
    debugPrint(
      '[LIVE_COHOST_PAGE][REMOVED] userId=$removedUserId; tearing down RTC',
    );
    unawaited(_endInvitedCohostSession());
  }

  void _onLiveSessionProviderUpdate() {
    // Forward host connectivity to the lifecycle coordinator on every
    // provider update (it fires on every socket connection-state change,
    // among other things) — same !_isCohostSession gate as
    // didChangeAppLifecycleState, for the same reason.
    final connectionState = _liveSessionProvider?.connectionState;
    if (connectionState != null) {
      _hostLifecycleCoordinator.onHostConnectivityChanged(
        connectionState,
        isHostLive:
            !_isCohostSession &&
            (_provider.isRecording || _liveStreamingService.isStreaming),
      );
    }

    final status = _liveSessionProvider?.sessionStatus;
    if (!_isCohostSession ||
        status == null ||
        !status.isTerminal ||
        _cohostTerminalCleanupStarted) {
      return;
    }

    _cohostTerminalCleanupStarted = true;
    debugPrint(
      '[LIVE_COHOST_PAGE][TERMINAL_RECEIVED] status=$status '
      'rtcStreaming=${_liveStreamingService.isStreaming} '
      'channelJoined=${_liveStreamingService.isChannelJoined}',
    );
    unawaited(_endInvitedCohostSession());
  }

  Future<void> _endInvitedCohostSession({bool notifyBackend = false}) async {
    try {
      if (notifyBackend) {
        final leaveConfirmed = await _liveSessionProvider?.leaveCohost();
        debugPrint(
          '[LIVE_COHOST_PAGE][LEAVE_BACKEND] confirmed=$leaveConfirmed',
        );
      }
      await _liveStreamingService.tearDownLiveRtcMedia();
      debugPrint('[LIVE_COHOST_PAGE][RTC_TEARDOWN_COMPLETE]');
      await _liveSessionProvider?.leaveLiveRoom();
      debugPrint('[LIVE_COHOST_PAGE][SOCKET_ROOM_LEFT]');

      _stopRecording();
      _provider.setLiveWithAudio(false);
      _provider.setLiveWithVideo(false);

      if (mounted && context.canPop()) {
        context.pop();
      }
    } catch (e, stackTrace) {
      debugPrint('[LIVE_COHOST_PAGE][RTC_TEARDOWN_ERROR] error=$e');
      debugPrint('$stackTrace');
      if (mounted) {
        AppSnackbar.showError(
          'Could not close the live camera cleanly. Please try again.',
          context: context,
        );
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    _hostLifecycleCoordinator.dispose();
    // Remove all listeners first
    _provider.removeListener(_onProviderUpdate);
    _cameraManager.removeListener(_onCameraUpdate);
    _liveStreamingService.removeListener(_onLiveStreamingUpdate);
    _liveSessionProvider?.removeListener(_onLiveSessionProviderUpdate);
    _cohostRemovedSub?.cancel();

    // Dispose managers
    _recordingManager.dispose();
    _cameraManager.dispose();
    // _liveStreamingManager.dispose() already tears the singleton fully
    // down via LiveStreamingService.reset() (engine release included) when
    // it's initialized. A second, separate stopStreaming()/
    // tearDownLiveRtcMedia() call used to run right after this — both
    // racing over the same singleton's engine/state with only non-atomic
    // bool/null guards between them. Removed; reset() alone is sufficient
    // for both the host and co-host case since we're leaving this page
    // entirely (no need to preserve the engine for reuse).
    _liveStreamingManager.dispose();
    _provider.dispose();

    if (_deepARService.isInitialized) {
      unawaited(_deepARService.dispose());
    }
    _filterPageDebounce?.cancel();
    _cameraSwitchingSafetyTimer?.cancel();
    _filterPageController.dispose();
    super.dispose();
  }

  Future<void> _onSwitchCamera() async {
    if (_provider.selectedModeIndex == 4) {
      // Video mode - switch video camera
      await _cameraManager.switchVideoCamera();
    } else {
      // Photo mode - switch mobile scanner camera
      await _cameraManager.switchCamera();
    }
  }

  Future<void> _onToggleFlash() async {
    await _cameraManager.toggleTorch();
    _provider.toggleTorch();
  }

  // Future<void> _navigateToCreate() async {
  //   // Apply any text overlays added in this preview screen before navigating.
  //   // await _applyOverlaysToImagesIfNeeded();
  //
  //   await _applyOverlaysToImagesIfNeeded();
  //   await Future.delayed(const Duration(milliseconds: 100)); // ensure write complete
  //
  //   final extra = <String, dynamic>{'images': _images, 'videos': _videos};
  //   if (widget.createPostExtras != null) {
  //     extra.addAll(widget.createPostExtras!);
  //   }
  //   context.push(AppRoutes.socialCreatePost, extra: extra);
  // }

  Future<void> _onTextTap() async {
    final result = await Navigator.push<SocialTextOverlayItem>(
      context,
      MaterialPageRoute(
        builder: (_) => SocialCameraTextEditorPage(
          cameraController: _cameraManager.cameraController,
        ),
      ),
    );

    if (!mounted || result == null) return;
    _provider.addOverlayText(
      result.withNormalizedPlacement(
        context: context,
        contentSize: _cameraContentSize(context),
        topLeftInSafeArea: result.position,
      ),
    );
  }

  /// Matches [SocialCameraBackground] FittedBox child dimensions.
  Size _cameraContentSize(BuildContext context) {
    final preview = _cameraManager.cameraController?.value.previewSize;
    if (preview != null && preview.width > 0 && preview.height > 0) {
      return Size(preview.height.toDouble(), preview.width.toDouble());
    }
    return MediaQuery.sizeOf(context);
  }

  Future<void> _openTextEditor({SocialTextOverlayItem? item}) async {
    // Use the extracted text overlay editor
    final result = await SocialTextOverlayEditor.show(context, item: item);
    if (result != null) {
      if (item != null) {
        _provider.updateOverlayText(result);
      } else {
        _provider.addOverlayText(result);
      }
    }
  }

  Future<void> _capturePhotoAndNavigate() async {
    File? file;

    // If Try AR mode with placed object, capture from AR view snapshot
    if (_provider.isArModeActive) {
      file = await _arCameraViewKey.currentState?.takeSnapshot();
      if (file == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not capture AR scene. Try again.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    } else if (_provider.useDeepARCamera && _provider.selectedEffect != null) {
      file = await _deepARService.takeSnapshot();
      if (file == null) {
        await _showDeepARCaptureError(
          'Could not capture photo with AR filter. Wait for the camera to load and try again.',
        );
        return;
      }
      // DeepAR output is already correctly oriented; do not mirror-flip.
    } else {
      // Otherwise, capture from normal camera (already flips if front camera)
      file = await _recordingManager.capturePhoto(
        previewKey: _previewKey,
        context: context,
      );
    }

    if (file != null && mounted) {
      final isVoteMode =
          _provider.postMode == SocialPostMode.vote ||
          _provider.selectedEffect?.id == 'vote';

      final effect = _provider.selectedEffect;

      // Preview screen first (Your Story | Next), then Next goes to create post
      // context.push(
      //   AppRoutes.socialPostPreviewSelect,
      //   extra: <String, dynamic>{
      //     'images': [
      //       SelectedImage(
      //         id: DateTime.now().millisecondsSinceEpoch.toString(),
      //         path: file.path,
      //       ),
      //     ],
      //     'videos': <SelectedVideo>[],
      //     'effect': effect,
      //     'postMode': isVoteMode ? SocialPostMode.vote : _provider.postMode,
      //     'voteState': _provider.voteState,
      //     'selectedSong': _provider.selectedSong,
      //   },
      // );

      await _releaseDeepARBeforeLeavingCapture();
      if (!mounted) return;

      context.push(
        AppRoutes.socialCreatePost,
        extra: <String, dynamic>{
          'images': [
            SelectedImage(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              path: file.path,
            ),
          ],
          'videos': <SelectedVideo>[],
          'textOverlays': List<SocialTextOverlayItem>.from(
            _provider.overlayTexts,
          ),
          'effect': effect,
          'postMode': isVoteMode ? SocialPostMode.vote : _provider.postMode,
          'voteState': _provider.voteState,
          'selectedSong': _provider.selectedSong,
        },
      );
    }
  }

  /// Flip image horizontally using image package
  Future<File> flipImageHorizontally(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image != null) {
        final flippedImage = img.flipHorizontal(image);
        final flippedBytes = img.encodeJpg(flippedImage);
        await file.writeAsBytes(flippedBytes, flush: true);
        debugPrint('Image flipped horizontally');
      }
    } catch (e) {
      debugPrint('Error flipping image: $e');
    }
    return file;
  }

  /// Render text overlays onto an image using Flutter's rendering pipeline
  Future<File> renderTextOverlaysOnImage(File file) async {
    try {
      if (_provider.overlayTexts.isEmpty) {
        return file; // No text overlays to render
      }

      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final uiImage = frame.image;
      final imageWidth = uiImage.width;
      final imageHeight = uiImage.height;

      final fallbackCanvas = SocialTextOverlayItem.overlayCanvasSize(context);

      // Create a picture recorder to draw text
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(
        recorder,
        Rect.fromLTWH(0, 0, imageWidth.toDouble(), imageHeight.toDouble()),
      );

      // Draw the original image first
      final paint = Paint();
      canvas.drawImage(uiImage, Offset.zero, paint);

      // Render each text overlay
      for (final overlay in _provider.overlayTexts) {
        try {
          final sourceCanvas = overlay.originalCanvasSize ?? fallbackCanvas;
          final scaleX = imageWidth / sourceCanvas.width;
          final scaleY = imageHeight / sourceCanvas.height;
          final x = overlay.position.dx * scaleX;
          final y = overlay.position.dy * scaleY;
          final fontSize = overlay.fontSize * scaleX;
          final displayText = overlay.isUppercase
              ? overlay.text.toUpperCase()
              : overlay.text;

          final textStyle = overlay.googleTextStyle(fontSize);

          // Create text painter
          final maxTextWidth = SocialTextOverlayItem.overlayMaxTextWidth(
            Size(imageWidth.toDouble(), imageHeight.toDouble()),
          );

          final textPainter = TextPainter(
            text: TextSpan(text: displayText, style: textStyle),
            textAlign: overlay.alignment,
            textDirection: TextDirection.ltr,
          );
          textPainter.layout(maxWidth: maxTextWidth);

          // Draw background if needed
          if (overlay.hasBackground) {
            final paddingX = 10 * scaleX;
            final paddingY = 6 * scaleY;
            final bgRect = Rect.fromLTWH(
              x - paddingX,
              y - paddingY,
              textPainter.width + paddingX * 2,
              textPainter.height + paddingY * 2,
            );
            final bgColor =
                overlay.backgroundColor ?? Colors.black.withValues(alpha: 0.5);
            final bgPaint = Paint()
              ..color = bgColor
              ..style = PaintingStyle.fill;
            canvas.drawRRect(
              RRect.fromRectAndRadius(bgRect, Radius.circular(12 * scaleX)),
              bgPaint,
            );
          }

          // Draw text
          textPainter.paint(canvas, Offset(x, y));
        } catch (e) {
          debugPrint('Error rendering text overlay ${overlay.id}: $e');
        }
      }

      // Convert picture to image
      final picture = recorder.endRecording();
      final renderedImage = await picture.toImage(imageWidth, imageHeight);
      final byteData = await renderedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData != null) {
        final pngBytes = byteData.buffer.asUint8List();
        // Convert PNG to JPG to maintain format
        final pngImage = img.decodeImage(pngBytes);
        if (pngImage != null) {
          final jpgBytes = img.encodeJpg(pngImage, quality: 95);
          await file.writeAsBytes(jpgBytes, flush: true);
          debugPrint('Text overlays rendered on image');
        }
      }

      // Dispose resources
      uiImage.dispose();
      picture.dispose();
      renderedImage.dispose();
    } catch (e) {
      debugPrint('Error rendering text overlays on image: $e');
    }
    return file;
  }

  /// Renders text overlays onto a video file using dart:ui PNG + FFmpeg overlay filter.
  Future<String> renderTextOverlaysOnVideo(
    String videoPath,
    List<SocialTextOverlayItem> overlays,
  ) async {
    debugPrint('\n🎬 ========== VIDEO OVERLAY RENDERING START ==========');
    debugPrint('Input video path: $videoPath');
    debugPrint('Number of overlays: ${overlays.length}');

    try {
      if (overlays.isEmpty) {
        debugPrint('⚠️ No overlays to render, returning original video');
        return videoPath;
      }

      final inputFile = File(videoPath);
      if (!await inputFile.exists()) {
        debugPrint('❌ Video file does not exist: $videoPath');
        return videoPath;
      }

      // Get actual video dimensions via FFprobe; fall back to screen size
      final screenSize = MediaQuery.of(context).size;
      int videoWidth = screenSize.width.round();
      int videoHeight = screenSize.height.round();
      try {
        final probeSession = await FFprobeKit.getMediaInformation(videoPath);
        final info = probeSession.getMediaInformation();
        if (info != null) {
          for (final stream in info.getStreams()) {
            final w = stream.getWidth();
            final h = stream.getHeight();
            if (w != null && h != null && w > 0 && h > 0) {
              videoWidth = w;
              videoHeight = h;
              break;
            }
          }
        }
      } catch (e) {
        debugPrint('FFprobe failed, using screen dimensions: $e');
      }

      debugPrint('Video dimensions: ${videoWidth}x$videoHeight');

      // Render overlays to a transparent PNG using Flutter dart:ui
      final pngPath = await _renderOverlaysToPng(
        overlays,
        videoWidth,
        videoHeight,
        screenSize,
        inputFile.parent.path,
      );

      if (pngPath == null) {
        debugPrint('❌ Failed to render overlay PNG, returning original video');
        return videoPath;
      }

      final directory = await getTemporaryDirectory();
      final outputPath =
          '${directory.path}/video_overlay_${DateTime.now().millisecondsSinceEpoch}.mp4';

      debugPrint('Output path: $outputPath');

      final args = <String>[
        '-y',
        '-i',
        videoPath,
        '-loop',
        '1',
        '-i',
        pngPath,
        '-filter_complex',
        '[0:v][1:v]overlay=0:0:shortest=1',
        '-map',
        '0:a?',
        '-c:v',
        'libx264',
        '-preset',
        'ultrafast',
        '-crf',
        '23',
        '-pix_fmt',
        'yuv420p',
        '-c:a',
        'aac',
        '-b:a',
        '128k',
        outputPath,
      ];

      debugPrint('Executing FFmpeg...');

      final session = await FFmpegKit.executeWithArguments(args);
      final returnCode = await session.getReturnCode();
      final logs = await session.getOutput();

      // Clean up temp overlay PNG
      try {
        await File(pngPath).delete();
      } catch (_) {}

      debugPrint('FFmpeg return code: $returnCode');

      if (ReturnCode.isSuccess(returnCode)) {
        final outputFile = File(outputPath);
        if (await outputFile.exists()) {
          final outputSize = await outputFile.length();
          debugPrint(
            '✅ SUCCESS: Output file created (${(outputSize / 1024 / 1024).toStringAsFixed(2)} MB)',
          );

          try {
            await inputFile.delete();
            debugPrint('Original file deleted');
          } catch (e) {
            debugPrint('Warning: Could not delete original file: $e');
          }

          debugPrint(
            '🎬 ========== VIDEO OVERLAY RENDERING SUCCESS ==========\n',
          );
          return outputPath;
        } else {
          debugPrint('❌ FAILED: Output file not created');
          debugPrint('FFmpeg logs:\n$logs');
        }
      } else {
        debugPrint('❌ FAILED: FFmpeg returned error code: $returnCode');
        debugPrint('FFmpeg logs:\n$logs');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ EXCEPTION during video overlay rendering:');
      debugPrint('Error: $e');
      debugPrint('Stack trace:\n$stackTrace');
    }

    debugPrint(
      '🎬 ========== VIDEO OVERLAY RENDERING FAILED - RETURNING ORIGINAL ==========\n',
    );
    return videoPath;
  }

  /// Renders [overlays] to a transparent PNG at [videoWidth]x[videoHeight]
  /// using Flutter's dart:ui engine. Returns the PNG file path, or null on failure.
  Future<String?> _renderOverlaysToPng(
    List<SocialTextOverlayItem> overlays,
    int videoWidth,
    int videoHeight,
    Size screenSize,
    String outputDir,
  ) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      final videoSize = Size(videoWidth.toDouble(), videoHeight.toDouble());

      for (final overlay in overlays) {
        final text = overlay.isUppercase
            ? overlay.text.toUpperCase()
            : overlay.text;
        if (text.isEmpty) continue;

        final sourceCanvas = overlay.originalCanvasSize ?? screenSize;
        var mapped = overlay.hasNormalizedPlacement
            ? overlay.resolveVideoPixelPosition(videoSize)
            : SocialTextOverlayItem.mapScreenPositionToCoverVideo(
                screenPosition: overlay.position,
                screenSize: sourceCanvas,
                videoSize: videoSize,
              );
        final scaledFontSize = overlay.hasNormalizedPlacement
            ? SocialTextOverlayItem.mapFontSizeToVideoPixels(
                fontSize: overlay.fontSize,
                sourceCanvasSize: sourceCanvas,
                videoPixelSize: videoSize,
              )
            : SocialTextOverlayItem.mapScreenFontSizeToCoverVideo(
                fontSize: overlay.fontSize,
                screenSize: sourceCanvas,
                videoSize: videoSize,
              );
        final clampedFontSize = scaledFontSize.clamp(10.0, 400.0);

        final textPainter = TextPainter(
          text: TextSpan(
            text: text,
            style: overlay.googleTextStyle(clampedFontSize),
          ),
          textAlign: overlay.alignment,
          textDirection: TextDirection.ltr,
        );
        textPainter.layout(
          maxWidth: SocialTextOverlayItem.overlayMaxTextWidth(videoSize),
        );

        if (overlay.hasBackground) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                mapped.dx - 10,
                mapped.dy - 6,
                textPainter.width + 20,
                textPainter.height + 12,
              ),
              const Radius.circular(12),
            ),
            Paint()
              ..color =
                  overlay.backgroundColor ??
                  Colors.black.withValues(alpha: 0.5),
          );
        }

        textPainter.paint(canvas, mapped);
      }

      final picture = recorder.endRecording();
      final image = await picture.toImage(videoWidth, videoHeight);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null) return null;

      final pngPath =
          '$outputDir/overlay_${DateTime.now().millisecondsSinceEpoch}.png';
      await File(pngPath).writeAsBytes(byteData.buffer.asUint8List());
      return pngPath;
    } catch (e) {
      debugPrint('Error rendering overlay PNG: $e');
      return null;
    }
  }

  /// Rotate video horizontally for front camera recordings
  /// Uses FFmpeg to flip the video horizontally
  Future<String?> _rotateVideoHorizontally(String videoPath) async {
    try {
      final inputFile = File(videoPath);
      if (!await inputFile.exists()) {
        debugPrint('Input video file does not exist: $videoPath');
        return null;
      }

      // Create output file path
      final directory = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final outputPath = '${directory.path}/rotated_video_$timestamp.mp4';

      // FFmpeg command to flip video horizontally
      // Using hflip filter to flip horizontally (mirror effect)
      final ffmpegCommand =
          '-i "$videoPath" -vf "hflip" -c:v libx264 -preset fast -crf 23 -c:a aac -b:a 128k "$outputPath"';

      debugPrint('Rotating video horizontally with FFmpeg...');
      debugPrint('FFmpeg command: $ffmpegCommand');

      final session = await FFmpegKit.execute(ffmpegCommand);
      final returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        debugPrint('Video rotated horizontally successfully');
        // Delete original file and return new path
        try {
          await inputFile.delete();
        } catch (e) {
          debugPrint('Error deleting original video: $e');
        }
        return outputPath;
      } else {
        final logs = await session.getOutput();
        debugPrint('FFmpeg error: ${logs ?? "Unknown error"}');
        debugPrint('Failed to rotate video, using original');
        return videoPath; // Return original if rotation fails
      }
    } catch (e) {
      debugPrint('Error rotating video horizontally: $e');
      return videoPath; // Return original if rotation fails
    }
  }

  /// Start in-app video recording (15s or 60s mode)
  Future<void> _startVideoRecording() async {
    bool success = false;

    // If DeepAR effect is selected, use DeepAR for recording
    if (_provider.useDeepARCamera && _provider.selectedEffect != null) {
      success = await _deepARService.startRecording();
      if (!success && mounted) {
        await _showDeepARCaptureError(
          'Could not start AR video recording. Wait for the camera to load and try again.',
        );
      }
    } else {
      // Otherwise, use normal camera recording
      success = await _recordingManager.startVideoRecording();
    }

    if (success) {
      _provider.setRecording(true);
      final maxSec = _provider.maxRecordingDurationSeconds;
      _recordingManager.startRecordingTimer(
        onDurationUpdate: (duration) {
          _provider.setRecordingDuration(duration);
          // Auto-stop when max duration reached
          if (duration.inSeconds >= maxSec) {
            _stopVideoRecording();
          }
        },
      );
    }
  }

  /// Stop in-app video recording and navigate to create post
  Future<void> _stopVideoRecording() async {
    // Stop timer and recording state immediately
    _recordingManager.stopRecordingTimer();
    _provider.setRecording(false);
    _provider.setRecordingDuration(Duration.zero);

    // Show loading dialog while processing video
    if (!mounted) return;
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      barrierDismissible: false,
      builder: (context) => const _VideoProcessingLoadingDialog(),
    );

    String? videoPath;
    bool isFrontCamera = false;

    try {
      // If DeepAR effect is selected, use DeepAR for recording
      final usedDeepARVideo =
          _provider.useDeepARCamera && _provider.selectedEffect != null;
      if (usedDeepARVideo) {
        videoPath = await _deepARService.stopRecording();
        if (videoPath == null && mounted) {
          await _showDeepARCaptureError(
            'Could not save AR video. Please try recording again.',
          );
        }
      } else {
        // Otherwise, use normal camera recording
        videoPath = await _recordingManager.stopVideoRecording();

        // Check if front camera
        if (videoPath != null && _cameraManager.cameraController != null) {
          isFrontCamera =
              _cameraManager.cameraController!.description.lensDirection ==
              CameraLensDirection.front;
        }
      }

      // Mirror-flip only for normal camera front-facing video, not DeepAR.
      if (videoPath != null && isFrontCamera && !usedDeepARVideo) {
        debugPrint('Front camera video detected, rotating horizontally...');
        videoPath = await _rotateVideoHorizontally(videoPath);
      }

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      if (videoPath != null && mounted) {
        // Keep overlays as Flutter layers on create-post preview (matches camera).
        // Text is burned into the file on post/draft via create-post FFmpeg pipeline.
        final isVoteMode =
            _provider.postMode == SocialPostMode.vote ||
            _provider.selectedEffect?.id == 'vote';

        // Preview screen first (Your Story | Next), then Next goes to create post
        // context.push(
        //   AppRoutes.socialPostPreviewSelect,
        //   extra: <String, dynamic>{
        //     'images': <SelectedImage>[],
        //     'videos': [
        //       SelectedVideo(
        //         id: DateTime.now().millisecondsSinceEpoch.toString(),
        //         path: videoPath,
        //       ),
        //     ],
        //     'effect': _provider.selectedEffect,
        //     'postMode': isVoteMode ? SocialPostMode.vote : _provider.postMode,
        //     'voteState': _provider.voteState,
        //     'selectedSong': _provider.selectedSong,
        //   },
        // );
        await _releaseDeepARBeforeLeavingCapture();
        if (!mounted) return;

        context.push(
          AppRoutes.socialCreatePost,
          extra: <String, dynamic>{
            'images': <SelectedImage>[],
            'videos': [
              SelectedVideo(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                path: videoPath,
              ),
            ],
            'textOverlays': List<SocialTextOverlayItem>.from(
              _provider.overlayTexts,
            ),
            'effect': _provider.selectedEffect,
            'postMode': isVoteMode ? SocialPostMode.vote : _provider.postMode,
            'voteState': _provider.voteState,
            'selectedSong': _provider.selectedSong,
          },
        );
      }
    } catch (e) {
      debugPrint('Error processing video: $e');
      // Close loading dialog on error
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error processing video: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _startRecording() {
    _provider.setRecording(true);
    _provider.setRecordingDuration(Duration.zero);
    _recordingManager.startRecordingTimer(
      onDurationUpdate: (duration) {
        _provider.setRecordingDuration(duration);
      },
    );
  }

  void _stopRecording() {
    _recordingManager.stopRecordingTimer();
    _provider.setRecording(false);
    _provider.setRecordingDuration(Duration.zero);
  }

  /// Start live streaming with Agora and optional Restream
  /// Note: Restream OAuth and configuration is done during mode selection,
  /// so this method just starts the streaming with already configured credentials.
  Future<void> _startLiveStreaming() async {
    try {
      // Prevent multiple parallel start attempts
      if (_provider.isStartingLive) {
        debugPrint('Start live requested while another start is in progress');
        return;
      }
      _provider.setStartingLive(true);

      // Dispose camera controller to release camera resource before Agora takes over
      // This prevents ERROR_CAMERA_IN_USE errors and CameraX assertion crashes
      if (_cameraManager.isCameraInitialized) {
        debugPrint(
          'SocialCreatePage: Releasing camera before Agora transition...',
        );
        await _cameraManager.disposeCamera();
        // Increased delay to ensure native hardware and observers are fully released
        await Future.delayed(const Duration(milliseconds: 600));
      }

      // If DeepAR is selected for preview/effects, ensure it's initialized and effect loaded
      if (_provider.useDeepARCamera && _provider.selectedEffect != null) {
        debugPrint(
          'Initializing DeepAR before starting live to apply effect...',
        );
        try {
          final initialized = await _deepARService.initialize();
          if (initialized) {
            await _deepARService.loadEffect(_provider.selectedEffect!.id);
            debugPrint(
              'DeepAR effect loaded for live: ${_provider.selectedEffect!.id}',
            );
          } else {
            debugPrint('DeepAR failed to initialize before live');
          }
        } catch (e) {
          debugPrint('Error initializing/loading DeepAR before live: $e');
        }
      }

      // Determine live subject from title input.
      // If user didn't add a title, use a safe default to satisfy backend validation.
      final rawTitle = _provider.titleController.text.trim();
      final liveSubject = rawTitle.isNotEmpty
          ? rawTitle
          : 'Live Stream Session';

      // Get user's profile image for the live stream
      final profileProvider = Provider.of<ProfileProvider>(
        context,
        listen: false,
      );
      final userImageUrl = profileProvider.userProfile?.userImage;

      // Start Agora streaming using SocialMedia_Live/create API for token.
      // This waits for channel join callback and returns success status.
      final channelJoined = await _liveStreamingService.startStreaming(
        liveSubject: liveSubject,
        profilePic: userImageUrl,
        audience18Plus: _provider.liveAudience18Plus,
        captionsEnabled: _provider.liveCaptionsEnabled,
        allowGifts: _provider.liveGiftsEnabled,
        useFrontCamera: _provider.liveUseFrontCamera,
        privacy: _provider.livePrivacy.wireValue,
      );

      if (!channelJoined) {
        // Clean up Agora resources if join failed (stopStreaming tears down video/camera)
        debugPrint('Channel join failed, cleaning up Agora resources...');
        try {
          await _liveStreamingService.stopStreaming();
        } catch (cleanupError) {
          debugPrint('Error during cleanup: $cleanupError');
        }
        throw Exception(
          'Failed to join Agora channel - Invalid token or connection issue',
        );
      }

      // If Restream is configured and enabled, start RTMP push
      // Now safe to call because channel join is confirmed
      if (_restreamService.isEnabled && _restreamService.isConfigured()) {
        debugPrint(
          'SocialCreatePage: Starting RTMP push to Restream with '
          'rtmpUrl=${_restreamService.rtmpUrl}, '
          'streamKey=${_restreamService.streamKey}, '
          'enabledPlatforms=${_restreamService.enabledPlatformNames}',
        );
        await _liveStreamingService.startRtmpPush(
          rtmpUrl: _restreamService.rtmpUrl!,
          streamKey: _restreamService.streamKey!,
        );
        _restreamService.setConnected(true);
        debugPrint(
          'SocialCreatePage: RTMP push to Restream started successfully. '
          'fullRtmpUrl=${_restreamService.getFullRtmpUrl()}',
        );
      }

      // Start UI recording state
      _startRecording();

      // Initialize comment manager for host
      if (_liveStreamingService.currentLiveId != null) {
        await _liveStreamingManager.commentManager.initializeForLive(
          _liveStreamingService.currentLiveId.toString(),
          socialMediaLiveId: _liveStreamingService.currentLiveId!,
        );
      }

      debugPrint('Live streaming started successfully');
    } catch (e) {
      debugPrint('Failed to start live streaming: $e');

      // Reinitialize camera if streaming failed so user can still use the UI
      if (!_cameraManager.isCameraInitialized &&
          _cameraManager.hasCameraPermission) {
        debugPrint('Reinitializing camera after streaming failure...');
        try {
          await _cameraManager.initializeCamera();
        } catch (cameraError) {
          debugPrint('Failed to reinitialize camera: $cameraError');
        }
      }

      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to start live stream: $e')),
        );
      }
    } finally {
      _provider.setStartingLive(false);
    }
  }

  /// Invite a single friend to the current live (video or audio).
  /// Uses /api/v2/SocialMedia_Live/addUser/:id with body { "userId": "mongo_id" }.
  /// Path param and body userId must be MongoDB ObjectIds.
  Future<void> inviteFriendToLive(FriendItem friend) async {
    final liveMongoId = _liveStreamingService.currentLiveMongoId;
    if (liveMongoId == null || liveMongoId.isEmpty) {
      debugPrint(
        'InviteFriendToLive: No current live Mongo ID available. User must be live before inviting.',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Start your live first before inviting friends.'),
          ),
        );
      }
      return;
    }

    final dio = ApiClient.instance;
    final userMongoId = friend.id;

    try {
      debugPrint(
        'InviteFriendToLive: inviting userId=$userMongoId to liveId=$liveMongoId',
      );
      final antMediaRoomId =
          _currentAntMediaRoomId ?? _liveStreamingService.antMediaRoomId;
      await dio.post(
        ApiEndpoints.addUserToSocialMediaLive(liveMongoId),
        data: {
          'userId': userMongoId,
          if (_provider.useAntMedia && antMediaRoomId != null) ...{
            'roomId': antMediaRoomId,
            'antmedia_roomId': antMediaRoomId,
          },
        },
      );
      debugPrint('InviteFriendToLive: invitation sent successfully');
    } catch (e) {
      debugPrint('InviteFriendToLive: failed to send invitation - $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to invite friend to live.')),
        );
      }
    }
  }

  /// True while the host is in an active live session (recording or publishing).
  bool _isActiveLiveSession() {
    return _provider.isRecording || _liveStreamingService.isStreaming;
  }

  /// Close (X) and power both use this: confirm first, then end live and offer download.
  Future<void> _handleLiveVideoCloseOrEnd() async {
    if (_isCohostSession) {
      await _leaveInvitedCohostSession();
      return;
    }
    if (_isActiveLiveSession()) {
      await _confirmEndLiveAndDownload();
    } else {
      await _exitLiveVideoMode();
    }
  }

  Future<void> _handleLiveAudioCloseOrEnd() async {
    if (_isCohostSession) {
      await _leaveInvitedCohostSession();
      return;
    }
    if (_isActiveLiveSession()) {
      await _confirmEndLiveAndDownload();
      return;
    }
    _provider.setLiveWithAudio(false);
    _provider.setSelectedModeIndex(3);
    _provider.setMicExpanded(false);
    _provider.clearSelectedFriends();
  }

  Future<void> _leaveInvitedCohostSession() async {
    if (_cohostTerminalCleanupStarted) return;
    _cohostTerminalCleanupStarted = true;
    await _endInvitedCohostSession(notifyBackend: true);
  }

  Future<void> _handleShareLive() async {
    final liveId = _liveStreamingService.currentLiveMongoId;
    if (liveId == null || liveId.trim().isEmpty) return;

    final liveProvider = context.read<SocialMediaLiveProvider>();
    final shareData = await liveProvider.shareSocialMediaLive(liveId);

    if (!mounted) return;

    if (shareData != null) {
      LiveShareBottomSheet.show(
        context,
        shareText: shareData.shareMessage,
        liveId: liveId,
        title: shareData.shareTitle,
      );
    }
  }

  /// Confirm end live, stop stream, then offer download of the saved recording.
  Future<void> _confirmEndLiveAndDownload() async {
    if (_isEndingLive || !_isActiveLiveSession()) return;

    _isEndingLive = true;
    OverlayEntry? endingProgress;

    void hideEndingProgress() {
      endingProgress?.remove();
      endingProgress = null;
    }

    try {
      final confirmed = await LiveEndDialogs.showEndLiveConfirmation(context);
      if (!confirmed || !mounted) return;

      debugPrint('[LIVE_REPLAY][END_START]');
      endingProgress = LiveEndDialogs.showEndingProgress(context);

      // Stop new host interactions immediately while the authoritative backend
      // end request is in flight.

      final provider = context.read<SocialMediaLiveProvider>();
      final liveId = _liveStreamingService.currentLiveMongoId;
      final sessionEventId =
          _liveStreamingService.currentLiveId?.toString() ?? liveId;

      // End on the backend before leaving the socket room or asking about the
      // replay. The backend DELETE is responsible for broadcasting live:ended
      // to every co-host and viewer in the room.
      debugPrint('[LIVE_REPLAY][BACKEND_END_START]');
      final dynamic endedLiveSummary = await _liveStreamingService
          .terminateLiveSession()
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              debugPrint('[LIVE_REPLAY][BACKEND_END_TIMEOUT]');
              return null;
            },
          );

      _stopRecording();

      // The backend has confirmed termination, so the host can now safely
      // leave RTC without creating a room where co-hosts continue alone.
      await _tearDownLiveMediaAfterHostEnd().timeout(
        const Duration(seconds: 10),
        onTimeout: () => debugPrint('[LIVE_REPLAY][RTC_TEARDOWN_TIMEOUT]'),
      );

      // Apply terminal state locally as a fallback. The host may not receive
      // its own broadcast, depending on backend socket semantics.
      if (sessionEventId != null) {
        await provider.handleLiveEnded(
          liveId: sessionEventId,
          reason: LiveEndReason.hostManualEnd,
        );
      }

      // Capture stats before resetting mode
      final summaryData = summary_data.LiveSessionSummaryData(
        liveId: (endedLiveSummary?.id ?? sessionEventId ?? '').toString(),
        socialMediaLiveId: (endedLiveSummary?.socialMediaLiveId ?? 0) as int,
        totalViews: ((endedLiveSummary?.audienceCount ?? 0) > 0)
            ? (endedLiveSummary.audienceCount as int)
            : provider.viewerCount,
        likes: ((endedLiveSummary?.likeCount ?? 0) > 0)
            ? (endedLiveSummary.likeCount as int)
            : _liveStreamingManager.commentManager.heartCount,
        comments: ((endedLiveSummary?.commentCount ?? 0) > 0)
            ? (endedLiveSummary.commentCount as int)
            : _liveStreamingManager.commentManager.commentCount,
        shares: 0,
        downloads: 0,
        duration: provider.liveDuration,
        isEnded: true,
        recordingUrl: endedLiveSummary?.recording?.playbackUrl as String?,
      );

      // Navigate to the summary page first, while the ending-progress overlay
      // is still covering the screen. Only reset the live-mode UI state (which
      // swaps this page back to its camera preview) once the summary page is
      // on top, so the camera is never visible mid-transition.
      if (mounted) {
        context.push('/social/live-summary', extra: summaryData);
      }

      await _exitLiveVideoMode();
      hideEndingProgress();
    } catch (e, s) {
      debugPrint('[LIVE_REPLAY][END_ERROR] error=$e');
      debugPrint('$s');
      hideEndingProgress();
      if (mounted) {
        AppSnackbar.showError(
          'Could not end the live session. Please check your connection and try again.',
        );
      }
    } finally {
      hideEndingProgress();
      if (mounted) {
        setState(() => _isEndingLive = false);
      }
    }
  }

  Future<void> _exitLiveVideoMode() async {
    debugPrint('[LIVE_REPLAY][EXIT_MODE]');
    _antMediaConnectionFailed = false;
    _provider.setLiveWithVideo(false);
    _provider.setLiveWithAudio(false);
    _provider.setSelectedModeIndex(3);
    _provider.setMicExpanded(false);
    _provider.clearSelectedFriends();
    _liveStreamingService.clearRecordingCache();

    // Ensure camera is reinitialized for regular mode
    if (!_cameraManager.isCameraInitialized &&
        _cameraManager.hasCameraPermission) {
      await _cameraManager.initializeCamera();
    }
  }

  /// Agora/Ant Media teardown after DELETE + download API (non-blocking for dialog).
  Future<void> _tearDownLiveMediaAfterHostEnd() async {
    try {
      if (_restreamService.isConnected && _restreamService.isConfigured()) {
        await _liveStreamingService.stopRtmpPush(
          rtmpUrl: _restreamService.rtmpUrl!,
          streamKey: _restreamService.streamKey!,
        );
        _restreamService.setConnected(false);
      }
      await _liveStreamingService.tearDownLiveRtcMedia();
    } catch (e) {
      debugPrint('SocialCreatePage: tearDownLiveMediaAfterHostEnd failed - $e');
    }
  }

  /// Stop live streaming
  Future<void> _stopLiveStreaming({
    LiveEndReason reason = LiveEndReason.hostManualEnd,
  }) async {
    try {
      // Stop RTMP push if active
      if (_restreamService.isConnected && _restreamService.isConfigured()) {
        debugPrint(
          'SocialCreatePage: Stopping RTMP push to Restream with '
          'rtmpUrl=${_restreamService.rtmpUrl}, '
          'streamKey=${_restreamService.streamKey}',
        );
        await _liveStreamingService.stopRtmpPush(
          rtmpUrl: _restreamService.rtmpUrl!,
          streamKey: _restreamService.streamKey!,
        );
        _restreamService.setConnected(false);
        debugPrint('SocialCreatePage: RTMP push to Restream stopped.');
      }

      // Stop Agora streaming
      await _liveStreamingService.endLiveSession(reason);

      // Stop UI recording state
      _stopRecording();

      // Reinitialize camera for preview after stopping Agora
      // This allows the camera preview to work again in the UI
      if (!_cameraManager.isCameraInitialized &&
          _cameraManager.hasCameraPermission) {
        debugPrint('Reinitializing camera after stopping Agora streaming...');
        await _cameraManager.initializeCamera();
      }

      debugPrint('Live streaming stopped successfully');
    } catch (e) {
      debugPrint('Failed to stop live streaming: $e');
    }
  }

  /// Start audio-only live streaming with Agora
  Future<void> _startAudioLiveStreaming() async {
    try {
      // Prevent multiple parallel start attempts
      if (_provider.isStartingLive) {
        debugPrint(
          'Start audio live requested while another start is in progress',
        );
        return;
      }
      _provider.setStartingLive(true);

      // Determine live subject from title input
      final rawTitle = _provider.liveTitleController.text.trim();
      final liveSubject = rawTitle.isNotEmpty ? rawTitle : 'Audio Live Session';

      // Get user's profile image for the audio live stream
      final profileProvider = Provider.of<ProfileProvider>(
        context,
        listen: false,
      );
      final userImageUrl = profileProvider.userProfile?.userImage;

      // Start Agora audio-only streaming
      final channelJoined = await _liveStreamingService.startStreaming(
        liveSubject: liveSubject,
        isAudioOnly: true,
        profilePic: userImageUrl,
        audience18Plus: _provider.liveAudience18Plus,
        captionsEnabled: _provider.liveCaptionsEnabled,
        allowGifts: _provider.liveGiftsEnabled,
        privacy: _provider.livePrivacy.wireValue,
      );

      if (!channelJoined) {
        debugPrint('Audio channel join failed, cleaning up...');
        try {
          await _liveStreamingService.stopStreaming();
        } catch (cleanupError) {
          debugPrint('Error during cleanup: $cleanupError');
        }
        throw Exception('Failed to join Agora channel for audio live');
      }

      // Start UI recording state
      _startRecording();

      debugPrint('Audio live streaming started successfully');
    } catch (e) {
      debugPrint('Failed to start audio live streaming: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to start audio live: $e')),
        );
      }
    } finally {
      _provider.setStartingLive(false);
    }
  }

  String _getBackgroundImage() {
    // Live with Video mode has its own background
    if (_provider.isLiveWithVideo) {
      return _liveVideoBackgroundPath;
    }
    if (_provider.selectedModeIndex == 4) {
      // Video mode
      return _videoBackgroundImagePath;
    }
    return _backgroundImagePath;
  }

  Future<void> _handleModeTap(int index) async {
    await _modeHandler.handleModeTap(
      context,
      index,
      onRecordingStop: _stopRecording,
      onVideoRecordingStop: () {
        _recordingManager.stopRecordingTimer();
        _provider.setRecording(false);
      },
    );
  }

  // Widget _buildLiveSubTab(
  //   String label,
  //   IconData icon,
  //   bool isSelected,
  //   VoidCallback onTap,
  // ) {
  //   // Plain text tabs: selected = white, unselected = gray.
  //   return GestureDetector(
  //     onTap: onTap,
  //     child: Padding(
  //       padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
  //       child: Text(
  //         label,
  //         style: GoogleFonts.poppins(
  //           fontSize: 14.sp,
  //           fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
  //           color: isSelected ? Colors.white : Colors.white.withOpacity(0.6),
  //         ),
  //       ),
  //     ),
  //   );
  // }
  /// Static content shown on the Go Live selection screen instead of a
  /// camera preview. The camera only turns on once the user taps Go live.
  Widget _buildLiveStartPlaceholder() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(_liveVideoBackgroundPath, fit: BoxFit.cover),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.6),
                Colors.black.withValues(alpha: 0.25),
                Colors.black.withValues(alpha: 0.7),
              ],
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.wifi_tethering_rounded,
                color: Colors.white,
                size: 48.w,
              ),
              SizedBox(height: 12.h),
              Text(
                'Ready to go live?',
                style: AppTypography.h5.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 6.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Text(
                  'Your camera turns on once you tap Go live',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLiveSubTab(
    String label,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30.r),
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xFF299FF1),
                    Color(0xFFB33BC2),
                    Color(0xFFF9246B),
                  ],
                )
              : null,
          color: isSelected ? null : Colors.transparent,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18.w, color: Colors.white),
            SizedBox(width: 8.w),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCaptureButtonWithFilters(BuildContext context) {
    if (_allFilters.isEmpty) {
      return const SizedBox.shrink();
    }

    final selectedFilterId = _provider.isArModeActive
        ? _provider.selectedArObject?.id
        : _provider.selectedEffect?.id;

    FilterItem? selectedFilter;
    if (selectedFilterId != null) {
      try {
        selectedFilter = _allFilters.firstWhere(
          (f) => f.id == selectedFilterId,
        );
      } catch (_) {
        selectedFilter = null;
      }
    }

    // Treat "none" as no filter for capture button visuals
    if (selectedFilter != null && selectedFilter.id == 'none') {
      selectedFilter = null;
    }

    final filterSize = 70.r;

    // Build filter chip widget
    Widget buildFilterWidget(FilterItem filter, bool isSelected) {
      final isNone = filter.id == 'none';
      return Container(
        width: filterSize,
        height: filterSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected
                ? const Color(0xFF4A6CF7)
                : Colors.white.withValues(alpha: 0.6),
            width: 2.w,
          ),
        ),
        child: ClipOval(
          child: isNone
              ? Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      // colors: [Color(0xFFFF6B6B), Color(0xFFFF9557)],
                      colors: [
                        // Color(0xFF4A6CF7),
                        // Color(0xFF6A5BFF),
                        Color(0xFF51A2FF), // blue
                        Color(0xFFAD46FF), // purple
                      ],
                    ),
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/icons/social/solar_camera_bold.webp',
                      width: 32.w,
                      height: 32.w,
                      fit: BoxFit.contain,
                      color: Colors.white,
                      colorBlendMode: BlendMode.srcIn,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 28.w,
                      ),
                    ),
                  ),
                )
              : filter.imagePath.isEmpty
              ? Container(
                  color: filter.backgroundColor ?? const Color(0xFF2A2A2A),
                  child: Icon(
                    filter.type == FilterType.arObject
                        ? Icons.view_in_ar
                        : Icons.auto_awesome,
                    color: Colors.white,
                    size: 28.w,
                  ),
                )
              : filter.imagePath.startsWith('http')
              ? Image.network(
                  filter.imagePath,
                  width: filterSize,
                  height: filterSize,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: filter.backgroundColor ?? const Color(0xFF2A2A2A),
                    child: Icon(
                      filter.type == FilterType.arObject
                          ? Icons.view_in_ar
                          : Icons.auto_awesome,
                      color: Colors.white,
                      size: 28.w,
                    ),
                  ),
                )
              : Image.asset(
                  filter.imagePath,
                  width: filterSize,
                  height: filterSize,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: filter.backgroundColor ?? const Color(0xFF2A2A2A),
                    child: Icon(
                      filter.type == FilterType.arObject
                          ? Icons.view_in_ar
                          : Icons.auto_awesome,
                      color: Colors.white,
                      size: 28.w,
                    ),
                  ),
                ),
        ),
      );
    }

    return SizedBox(
      height: 90.h,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Filters row: PageView with snap-by-filter (no free scroll)
          SizedBox(
            height: 90.h,
            width: double.infinity,
            child: PageView.builder(
              key: PageStorageKey<String>('social_create_filter_page'),
              controller: _filterPageController,
              physics: const PageScrollPhysics(),
              itemCount: _allFilters.length,
              allowImplicitScrolling: true,
              onPageChanged: (index) {
                // Immediate debug
                debugPrint('PageView raw onPageChanged index=$index');
                // Debounce rapid page changes - only apply when user stops on a page
                _filterPageDebounce?.cancel();
                _filterPageDebounce = Timer(
                  const Duration(milliseconds: 350),
                  () async {
                    if (_isApplyingFilterFromScroll) return;
                    if (!mounted) return;
                    _currentFilterIndex = index;
                    final filter = _allFilters[index];
                    debugPrint(
                      'Filter page changed (debounced): index=$index, id=${filter.id}, name=${filter.name}',
                    );
                    // Prevent provider-triggered rebuilds while applying filter from scroll
                    _isApplyingFilterFromScroll = true;
                    final currentFilterId = _provider.isArModeActive
                        ? _provider.selectedArObject?.id
                        : _provider.selectedEffect?.id;
                    if (currentFilterId != filter.id) {
                      await _handleFilterTap(filter, fromScroll: true);
                    }
                    _isApplyingFilterFromScroll = false;
                    // Ensure PageView stays on this page (animate to avoid rebuild jumps)
                    if (_filterPageController.hasClients) {
                      try {
                        await _filterPageController.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                        );
                      } catch (_) {
                        // ignore if controller disposed
                      }
                    }
                    if (mounted) setState(() {});
                  },
                );
              },
              itemBuilder: (context, index) {
                final filter = _allFilters[index];
                final isSelected = index == _currentFilterIndex;
                return Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      if (!mounted) return;
                      _filterPageDebounce?.cancel();
                      _currentFilterIndex = index;
                      // Animate to center
                      if (_filterPageController.hasClients) {
                        try {
                          await _filterPageController.animateToPage(
                            index,
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          );
                        } catch (_) {
                          // ignore if controller disposed
                        }
                      }
                      if (!mounted) return;
                      // Apply filter on tap
                      final currentFilterId = _provider.isArModeActive
                          ? _provider.selectedArObject?.id
                          : _provider.selectedEffect?.id;
                      if (currentFilterId != filter.id) {
                        _isApplyingFilterFromScroll = true;
                        await _handleFilterTap(filter, fromScroll: false);
                        _isApplyingFilterFromScroll = false;
                      }
                      if (mounted) setState(() {});
                    },
                    child: SizedBox(
                      width: filterSize,
                      height: filterSize,
                      child: buildFilterWidget(filter, isSelected),
                    ),
                  ),
                );
              },
            ),
          ),

          // Capture button centered on top
          GestureDetector(
            onTap: () async {
              if (_provider.selectedModeIndex == 3) {
                await _capturePhotoAndNavigate();
              } else if (_provider.selectedModeIndex == 0 ||
                  _provider.selectedModeIndex == 1 ||
                  _provider.selectedModeIndex == 4) {
                // 60s, 15s, or Video - video recording
                if (_provider.isArModeActive) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Video recording in AR is not supported. '
                          'Switch off AR to record your video.',
                        ),
                        duration: Duration(seconds: 4),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                  return;
                }
                final isCurrentlyRecording =
                    (_provider.useDeepARCamera &&
                        _provider.selectedEffect != null)
                    ? _deepARService.isRecording
                    : _recordingManager.isVideoRecording;
                if (isCurrentlyRecording) {
                  await _stopVideoRecording();
                } else {
                  await _startVideoRecording();
                }
              } else {
                if (_provider.isRecording) {
                  _stopRecording();
                } else {
                  _startRecording();
                }
              }
            },
            child: Builder(
              builder: (context) {
                final isVideoMode =
                    _provider.selectedModeIndex == 0 ||
                    _provider.selectedModeIndex == 1 ||
                    _provider.selectedModeIndex == 4;
                final isRecordingVideo =
                    (_provider.useDeepARCamera &&
                        _provider.selectedEffect != null)
                    ? _deepARService.isRecording
                    : _recordingManager.isVideoRecording;

                // 60s/15s video mode: show record or stop button
                if (isVideoMode) {
                  return SizedBox(
                    width: 80.w,
                    height: 80.h,
                    child: SvgPicture.asset(
                      isRecordingVideo
                          ? 'assets/icons/social/social_create_stop_button.svg'
                          : 'assets/icons/social/social_create_record_button.svg',
                      width: 80.w,
                      height: 80.h,
                      fit: BoxFit.contain,
                    ),
                  );
                }

                // Photo/other: show capture circle
                return Container(
                  width: 80.w,
                  height: 80.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.w),
                  ),
                  child: Center(
                    child: Container(
                      width: 70.w,
                      height: 70.h,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: selectedFilter == null
                            ? const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  // Color(0xFF4A6CF7),
                                  // Color(0xFF6A5BFF)
                                  Color(0xFF51A2FF), // blue
                                  Color(0xFFAD46FF), // purple
                                ],
                              )
                            : null,
                        color: selectedFilter != null ? Colors.white : null,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: selectedFilter == null
                          ? Center(
                              child: Image.asset(
                                'assets/icons/social/solar_camera_bold.webp',
                                width: 36.w,
                                height: 36.w,
                                fit: BoxFit.contain,
                                color: Colors.white,
                                colorBlendMode: BlendMode.srcIn,
                                errorBuilder: (_, __, ___) => Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 32.w,
                                ),
                              ),
                            )
                          : _buildFilterPreviewImage(selectedFilter),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUiControlsStack(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final modeLabels = [
      localizations.translate('socialCreateMode60s') ?? '60s',
      localizations.translate('socialCreateMode15s') ?? '15s',
      localizations.translate('socialCreateModeText') ?? 'Text',
      localizations.translate('socialCreateModePhoto') ?? 'Photo',
      localizations.translate('socialCreateModeVideo') ?? 'Video',
      localizations.translate('socialCreateModeLive') ?? 'Live',
      localizations.translate('socialCreateModeAudio') ?? 'Audio',
      localizations.translate('socialCreateModeTemplates') ?? 'Templates',
      localizations.translate('socialCreateModeBusiness') ?? 'Tag Business',
    ];

    return SafeArea(
      child: Stack(
        children: [
          // Music pill - top center (only show when a song is selected)
          if (!_provider.isDraggingOverlay &&
              _provider.selectedSong != null) ...[
            Positioned(
              top: 12.h,
              left: 0,
              right: 0,
              child: Center(
                child: SocialMusicPill(
                  title: _provider.selectedSong!.title,
                  onRemove: () {
                    _provider.clearSelectedSong();
                  },
                ),
              ),
            ),
          ],
          // AR object scale controls (only when AR mode and an object is selected)
          if (_provider.isArModeActive &&
              _provider.selectedArObject != null) ...[
            Positioned(
              right: 16.w,
              bottom: 300.h,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildArScaleButton(
                    icon: Icons.add,
                    onTap: () =>
                        _arCameraViewKey.currentState?.increaseObjectScale(),
                  ),
                  SizedBox(height: 12.h),
                  _buildArScaleButton(
                    icon: Icons.remove,
                    onTap: () =>
                        _arCameraViewKey.currentState?.decreaseObjectScale(),
                  ),
                ],
              ),
            ),
          ],
          // Text overlay gesture handlers - visible and draggable
          // Hide text overlays in video mode (index 4)
          if (_provider.selectedModeIndex != 4) ...[
            for (final item in _provider.overlayTexts)
              Builder(
                builder: (context) {
                  final mq = MediaQuery.of(context);
                  final displayTopLeft =
                      SocialTextOverlayItem.coverDisplayTopLeftInSafeArea(
                        overlay: item,
                        viewportSize: mq.size,
                        contentPixelSize: _cameraContentSize(context),
                        safeAreaPadding: mq.padding,
                      );
                  return Positioned(
                    top: displayTopLeft.dy,
                    left: displayTopLeft.dx,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (!_provider.isDraggingOverlay) {
                          _openTextEditor(item: item);
                        }
                      },
                      onPanStart: (details) {
                        _provider.setDraggingOverlay(true);
                        _provider.setNearDelete(false);
                      },
                      onPanUpdate: (details) {
                        final canvasSize =
                            SocialTextOverlayItem.overlayCanvasSize(context);
                        final overlayTexts = _provider.overlayTexts;
                        final index = overlayTexts.indexWhere(
                          (t) => t.id == item.id,
                        );
                        if (index == -1) {
                          return;
                        }
                        final current = overlayTexts[index];
                        final newDx = (current.position.dx + details.delta.dx)
                            .clamp(0.0, canvasSize.width - 100);
                        final newDy = (current.position.dy + details.delta.dy)
                            .clamp(0.0, canvasSize.height - 100);
                        final safeTopLeft = Offset(newDx, newDy);
                        _provider.updateOverlayText(
                          current
                              .copyWith(position: safeTopLeft)
                              .withNormalizedPlacement(
                                context: context,
                                contentSize: _cameraContentSize(context),
                                topLeftInSafeArea: safeTopLeft,
                              ),
                        );

                        _provider.setNearDelete(
                          newDy > canvasSize.height * 0.8,
                        );
                      },
                      onPanEnd: (details) {
                        final size = MediaQuery.of(context).size;
                        // Trash behavior: drop in bottom 20% to delete
                        final overlayTexts = _provider.overlayTexts;
                        final index = overlayTexts.indexWhere(
                          (t) => t.id == item.id,
                        );
                        if (index != -1 &&
                            overlayTexts[index].position.dy >
                                size.height * 0.8) {
                          _provider.removeOverlayText(item.id);
                        }
                        _provider.setDraggingOverlay(false);
                        _provider.setNearDelete(false);
                      },
                      onPanCancel: () {
                        _provider.setDraggingOverlay(false);
                        _provider.setNearDelete(false);
                      },
                      // Match editor/preview wrap width for consistent line breaks while recording.
                      child: Builder(
                        builder: (context) {
                          final canvasSize =
                              SocialTextOverlayItem.overlayCanvasSize(context);
                          final maxTextWidth =
                              SocialTextOverlayItem.overlayMaxTextWidth(
                                canvasSize,
                                horizontalInset: 56.w * 2,
                              );
                          final displayText = item.isUppercase
                              ? item.text.toUpperCase()
                              : item.text;
                          return Container(
                            constraints: BoxConstraints(maxWidth: maxTextWidth),
                            padding: item.hasBackground
                                ? EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 6.h,
                                  )
                                : EdgeInsets.symmetric(
                                    horizontal: 8.w,
                                    vertical: 4.h,
                                  ),
                            decoration: item.hasBackground
                                ? BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(12.r),
                                  )
                                : null,
                            child: Text(
                              displayText,
                              textAlign: item.alignment,
                              softWrap: true,
                              overflow: TextOverflow.visible,
                              style: item.googleTextStyle(item.fontSize.sp),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
          ],
          // Right toolbar icons
          if (!_provider.isDraggingOverlay) ...[
            Positioned(
              right: 7.w,
              top: 12.h,
              child: SocialRightToolbar(
                isMicExpanded: _provider.isMicExpanded,
                isTorchOn: _provider.isTorchOn,
                onCameraSwitch: _onSwitchCamera,
                onFlashToggle: _onToggleFlash,
                onTextTap: _onTextTap,
                onToggleMic: () {
                  _provider.toggleMicExpanded();
                },
                onMusicTap: () async {
                  final song = await AddSongBottomSheet.show(context);
                  if (song != null) {
                    _provider.setSelectedSong(song);
                  }
                },
              ),
            ),
          ],
          // Delete icon at bottom - always visible when dragging
          if (_provider.isDraggingOverlay) ...[
            Positioned(
              left: 0,
              right: 0,
              bottom: 20.h,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: _provider.isNearDelete
                        ? Colors.red.withValues(alpha: 0.95)
                        : Colors.black.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(25.r),
                    boxShadow: [
                      BoxShadow(
                        color: _provider.isNearDelete
                            ? Colors.red.withValues(alpha: 0.5)
                            : Colors.black.withValues(alpha: 0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                        size: _provider.isNearDelete ? 28.w : 24.w,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        _provider.isNearDelete
                            ? 'Release to delete'
                            : 'Drag here to remove',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 14.sp,
                          fontWeight: _provider.isNearDelete
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],

          // Sub-tabs (60s, 15s, Photo, Voice, Text) + gallery picker - only in Post tab.
          // Do NOT show on Live screen (mainTabIndex == 2).
          if (_provider.mainTabIndex == 0 &&
              !(_provider.isCaptured && _provider.selectedEffect != null) &&
              !_provider.isDraggingOverlay &&
              _provider.mainTabIndex != 2) ...[
            Positioned(
              left: 11.w,
              right: 11.w,
              bottom: _provider.isLiveWithVideo ? 180.h : 200.h,
              child: Row(
                children: [
                  Expanded(
                    child: SocialModeSelector(
                      labels: [
                        modeLabels[0], // 60s
                        modeLabels[1], // 15s
                        modeLabels[3], // Photo
                        modeLabels[6], // Audio/Voice
                        modeLabels[2], // Text
                      ],
                      selectedIndex: _provider.selectedModeIndex == 0
                          ? 0
                          : _provider.selectedModeIndex == 1
                          ? 1
                          : _provider.selectedModeIndex == 3
                          ? 2
                          : _provider.selectedModeIndex == 6
                          ? 3
                          : _provider.selectedModeIndex == 2
                          ? 4
                          : 2,
                      isRecording: _provider.isRecording,
                      recordingDuration: _provider.recordingDuration,
                      isVideoMode:
                          _provider.selectedModeIndex == 0 ||
                          _provider.selectedModeIndex == 1 ||
                          _provider.selectedModeIndex == 4,
                      maxDurationSeconds: _provider.maxRecordingDurationSeconds,
                      onModeTap: (index) async {
                        final actualIndex = index == 0
                            ? 0
                            : index == 1
                            ? 1
                            : index == 2
                            ? 3
                            : index == 3
                            ? 6
                            : 2;
                        await _handleModeTap(actualIndex);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Bottom indicator bar (shown for Live with Video)
          if (_provider.isLiveWithVideo) ...[
            Positioned(
              left: 0,
              right: 0,
              bottom: 3.h,
              child: Center(
                child: Container(
                  width: 124.w,
                  height: 6.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2A2A),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
              ),
            ),
          ],
          // Live with Video UI (shown when Live with Video is active)
          if (_provider.isLiveWithVideo) ...[
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SocialLiveWithVideoControls(
                titleController: _provider.titleController,
                onRecordTap: () {
                  // Handle go live action
                  if (_provider.isRecording) {
                    _stopRecording();
                  } else {
                    _startRecording();
                  }
                },
                isRecording: _provider.isRecording,
              ),
            ),
          ],
          // Small tutorial overlay for Try AR mode (center of screen)
          if (_provider.isArModeActive && _showArTutorial) ...[
            Positioned.fill(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: const Color(0xFF4A6CF7),
                        width: 1.2,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'How to use AR',
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {
                                if (mounted) {
                                  setState(() {
                                    _showArTutorial = false;
                                  });
                                }
                              },
                              child: Icon(
                                Icons.close,
                                size: 18.w,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          '1. Move your phone slowly to find a flat surface.',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '2. When a grid/net appears, the surface is ready.',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '3. Tap "Objects" and pick an object to place it.',
                          style: AppTypography.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
          // Capture button and filters row - combined horizontal scrollable row
          Positioned(
            left: 0,
            right: 0,
            bottom: 80.h, // Above main tab bar
            child: IgnorePointer(
              ignoring:
                  !(_provider.mainTabIndex == 0 &&
                      !(_provider.isCaptured &&
                          _provider.selectedEffect != null) &&
                      !_provider.isLiveWithVideo &&
                      !_provider.isDraggingOverlay),
              child: Opacity(
                opacity:
                    (_provider.mainTabIndex == 0 &&
                        !(_provider.isCaptured &&
                            _provider.selectedEffect != null) &&
                        !_provider.isLiveWithVideo &&
                        !_provider.isDraggingOverlay)
                    ? 1
                    : 0,
                child: _isLoadingFilters || _allFilters.isEmpty
                    ? Center(
                        child: SizedBox(
                          height: 80.h,
                          width: 80.w,
                          child: const ThemedLoader(
                            useLightColor: true,
                            strokeWidth: 2,
                          ),
                        ),
                      )
                    : _buildCaptureButtonWithFilters(context),
              ),
            ),
          ),

          // Main tab bar at bottom
          if (!_provider.isDraggingOverlay) ...[
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SocialMainTabBar(
                selectedIndex: _provider.mainTabIndex,
                // onTabTap: (index) {
                //   _provider.setMainTabIndex(index);
                //   if (index == 2) {
                //     // Live tab - show sub-tabs for live with video/audio
                //     // This will be handled in the Live tab view
                //   }
                // },
                onTabTap: (index) {
                  _provider.setMainTabIndex(index);

                  switch (index) {
                    case 0:
                      // POST
                      break;

                    case 1:
                      // TEMPLATES
                      break;

                    case 2:
                      // CHALLENGES
                      break;

                    case 3:
                      // LIVE
                      // Live tab - show sub-tabs for live with video/audio
                      break;
                  }
                },
                trailing: _provider.mainTabIndex == 0
                    ? SocialGalleryPickerButton(size: 44)
                    : null,
              ),
            ),
          ],
          // Close button (X) - top-left with circular semi-transparent background
          if (!_provider.isDraggingOverlay) ...[
            Positioned(
              left: 16.w,
              top: 10.h,
              child: GestureDetector(
                onTap: () {
                  if (_provider.selectedEffect != null) {
                    _provider.setSelectedEffect(null);
                    _provider.setCaptured(false);
                    _provider.setRecording(false);
                    _provider.setRecordingDuration(Duration.zero);
                    _recordingManager.stopRecordingTimer();
                    _provider.setSelectedModeIndex(3); // Reset to Photo
                  } else {
                    Navigator.of(context).pop();
                  }
                },
                child: Container(
                  width: 40.w,
                  height: 40.h,
                  decoration: BoxDecoration(
                    color: AppColors.cameraSemiTransparentWhite23,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(Icons.close, color: Colors.white, size: 20.w),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final modeLabels = [
      localizations.translate('socialCreateMode60s') ?? '60s',
      localizations.translate('socialCreateMode15s') ?? '15s',
      localizations.translate('socialCreateModeText') ?? 'Text',
      localizations.translate('socialCreateModePhoto') ?? 'Photo',
      localizations.translate('socialCreateModeVideo') ?? 'Video',
      localizations.translate('socialCreateModeLive') ?? 'Live',
      localizations.translate('socialCreateModeAudio') ?? 'Audio',
      localizations.translate('socialCreateModeTemplates') ?? 'Templates',
      localizations.translate('socialCreateModeBusiness') ?? 'Tag Business',
    ];

    // Show Templates view when Templates tab is selected
    if (_provider.mainTabIndex == 1) {
      return SocialTemplatesView(
        selectedCategory: _provider.selectedTemplateCategory,
        onCategoryChanged: (index) {
          _provider.setSelectedTemplateCategory(index);
        },
        onClose: () {
          _provider.setMainTabIndex(0); // Reset to Post tab
          _provider.setSelectedTemplateCategory(0);
        },
      );
    }
    if (_provider.mainTabIndex == 2) {
      return Scaffold(
        backgroundColor: const Color(0xFF111111),
        body: SafeArea(
          child: ChallengeHomeView(
            onItemTap: (value) async {
              print("Selected Challenge : ${value.name}");
              if (value == ChallengeType.quickVote) {
                context.push(
                  AppRoutes.socialCreateQuickVoteChallenge,
                  extra: {
                    "title": "Quick Vote",
                    "challengeType": ChallengeType.quickVote,
                  },
                );
              }
              if (value == ChallengeType.vsChallenge) {
                final result = await showVsChallengeBottomSheet(context);

                if (result == null) return;

                context.push(
                  AppRoutes.socialCreateVsChallenge,
                  extra: {
                    "title": result.title,
                    "challengeType": result.challengeType,
                    "vsCategory": result.category,
                  },
                );

                return;
              }
              if (value == ChallengeType.rating) {
                context.push(
                  AppRoutes.createRatingChallenge,
                  extra: {
                    "title": "Rating",
                    "challengeType": ChallengeType.rating,
                  },
                );

                return;
              }
              if (value == ChallengeType.opinion) {
                context.push(
                  AppRoutes.createOpinion,
                  extra: {
                    "title": "Opinion",
                    "challengeType": ChallengeType.opinion,
                  },
                );

                return;
              }
              if (value == ChallengeType.local) {
                context.push(
                  AppRoutes.createLocal,
                  extra: {
                    "title": "Local",
                    "challengeType": ChallengeType.local,
                  },
                );

                return;
              }
              if (value == ChallengeType.business) {
                context.push(
                  AppRoutes.createBusiness,
                  extra: {
                    "title": "Business",
                    "challengeType": ChallengeType.business,
                  },
                );

                return;
              }
              if (value == ChallengeType.group) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => GroupScreen()),
                );

                return;
              }
            },
            onClose: () {
              _provider.setMainTabIndex(0); // Reset to Post tab
              _provider.setSelectedTemplateCategory(0);
            },
          ),
        ),
      );
    }

    // Show Live with Video view when Live with Video mode is active
    if (_provider.isLiveWithVideo) {
      // Build camera preview based on current state
      // The preview will update when the widget rebuilds (e.g., when Agora initializes)
      Widget? cameraPreview;

      if (_provider.useAntMedia) {
        cameraPreview = Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_provider.isStartingLive)
                  const ThemedLoader(useLightColor: true)
                else
                  Icon(Icons.live_tv, color: Colors.white54, size: 64.w),
                SizedBox(height: 16.h),
                Text(
                  _provider.isStartingLive
                      ? 'Connecting to Ant Media...'
                      : _antMediaConnectionFailed
                      ? 'Connection failed. Tap Go Live to retry.'
                      : 'Tap Go Live to start streaming',
                  style: TextStyle(color: Colors.white70, fontSize: 16.sp),
                ),
              ],
            ),
          ),
        );
      } else if (_liveStreamingService.isInitialized &&
          _liveStreamingService.engine != null) {
        // Agora is initialized - use Agora preview
        cameraPreview = AgoraCameraPreview(
          rtcEngine: _liveStreamingService.engine,
        );
        debugPrint('SocialCreatePage: Using Agora camera preview');
      } else if (_provider.useDeepARCamera) {
        // DeepAR camera
        cameraPreview = DeepARCameraWidget(
          initialEffect: _provider.selectedEffect?.id,
          onInitialized: () {
            debugPrint('DeepAR camera initialized for live video');
          },
          onError: (error) {
            debugPrint('DeepAR error in live video: $error');
          },
        );
      } else if (!_provider.isLiveWithVideo &&
          _cameraManager.cameraController != null &&
          _cameraManager.cameraController!.value.isInitialized) {
        // Flutter camera - only when NOT in live video mode.
        // In live mode we use Agora/DeepAR; camera is disposed when live starts.
        cameraPreview = ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width:
                  _cameraManager.cameraController!.value.previewSize?.height ??
                  1080,
              height:
                  _cameraManager.cameraController!.value.previewSize?.width ??
                  1920,
              child: CameraPreview(_cameraManager.cameraController!),
            ),
          ),
        );
      } else {
        // Fallback - show loading indicator instead of black screen
        cameraPreview = Container(
          color: Colors.black,
          child: const Center(child: ThemedLoader(useLightColor: true)),
        );
        debugPrint(
          'SocialCreatePage: No camera preview available, showing loading indicator',
        );
      }

      return ListenableBuilder(
        listenable: Listenable.merge([
          _liveStreamingService,
          _provider,
          // if (_provider.useAntMedia) _antMediaService,
        ]),
        builder: (context, _) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            _handleLiveVideoCloseOrEnd();
          },
          child: SocialLiveWithVideoView(
            titleController: _provider.titleController,
            selectedFriends: _provider.selectedFriends,
            cameraPreview: cameraPreview,
            commentManager: _liveStreamingManager.commentManager,
            socialMediaLiveId: _liveStreamingService.currentLiveId,
            liveMongoId: _liveStreamingService.currentLiveMongoId,
            audienceCount: _liveStreamingService.audienceCount,
            selectedSongTitle: _provider.selectedSong?.title,
            onRemoveSong: () => _provider.setSelectedSong(null),
            onRemoveFriend: (index) {
              _provider.removeFriend(index);
            },
            onMusicTap: () async {
              final song = await AddSongBottomSheet.show(context);
              if (song != null) {
                _provider.setSelectedSong(song);
              }
            },
            onEndLive: _handleLiveVideoCloseOrEnd,
            onEffectsTap: () async {
              final EffectItem? selected = await EffectsBottomSheet.show(
                context,
              );
              if (selected != null) {
                await _applySelectedEffect(selected);
              }
            },
            onShareTap: _handleShareLive,
            onMoreTap: () {
              LiveSettingsBottomSheet.show(
                context,
                provider: _provider,
                liveProvider: context.read<SocialMediaLiveProvider>(),
                liveId: _liveStreamingService.currentLiveMongoId.toString(),
              );
            },
            onClose: _handleLiveVideoCloseOrEnd,
            onBringFriendsTap: () async {
              final liveProvider = context.read<SocialMediaLiveProvider>();

              final invited = await BringFriendsV2BottomSheet.show(
                context,
                liveId: _liveStreamingService.currentLiveMongoId ?? '',
                provider: liveProvider,
              );

              if (invited == true) {
                liveProvider.getInviteGuestList(
                  liveId: _liveStreamingService.currentLiveMongoId ?? '',
                );
              }
            },
            onRecordTap: () async {
              if (_provider.isRecording) {
                await _handleLiveVideoCloseOrEnd();
              } else {
                await _startLiveStreaming();
              }
            },
            isRecording: _provider.isRecording,
            isStartingLive: _provider.isStartingLive,
            recordingDuration: _provider.recordingDuration,
            selectedModeIndex: _provider.selectedModeIndex,
            modeLabels: modeLabels,
            onModeTap: (index) async {
              _provider.setSelectedModeIndex(index);
              // Stop recording if switching modes
              if (_provider.isRecording) {
                _stopRecording();
              }
              // Navigate to Audio Record page when Audio mode is selected (index 6)
              if (index == 6) {
                context.push(AppRoutes.socialAudioRecord);
              }
              // Show Live options bottom sheet when Live is clicked (index 5)
              if (index == 5) {
                final option = await LiveOptionsBottomSheet.show(context);
                if (option == LiveOptionType.video) {
                  // Check camera + microphone permission (no request - use PermissionHelper)
                  if (!mounted) return;
                  final hasCameraAndMic = await PermissionHelper.instance
                      .checkCameraAndMicForFeature(
                        context,
                        featureName: 'live streaming',
                      );
                  if (!hasCameraAndMic) return;
                  // Ask if user wants to use Agora or Ant Media
                  if (mounted) {
                    final choice = await RestreamChoiceBottomSheet.show(
                      context,
                    );
                    if (choice == null) return; // User cancelled

                    _provider.setUseAntMedia(
                      choice == LiveStreamChoice.antMedia,
                    );
                    _provider.setUseRestream(false);

                    if (_provider.useAntMedia) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Connecting to Ant Media...'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    } else {
                      _restreamService.clear();
                    }
                  }

                  // Initialize Agora with video preview before setting live mode (only when not using Ant Media)
                  if (!_provider.useAntMedia &&
                      !_liveStreamingService.isInitialized) {
                    debugPrint(
                      'Initializing Agora before entering live video mode...',
                    );
                    try {
                      await _liveStreamingService.initialize();
                      await _liveStreamingService.ensureVideoPreview(
                        useFrontCamera: _provider.liveUseFrontCamera,
                      );
                      debugPrint(
                        'Agora initialized with video preview before live mode',
                      );
                    } catch (e) {
                      debugPrint(
                        'Failed to initialize Agora before live mode: $e',
                      );
                      // Continue anyway - will initialize when starting live
                    }
                  }

                  // Set Live with Video mode
                  _provider.setLiveWithVideo(true);
                  _provider.setLiveWithAudio(false);
                  _provider.setSelectedModeIndex(5); // Keep Live selected
                } else if (option == LiveOptionType.audio) {
                  // Ask if user wants Agora or Ant Media (same as video)
                  if (mounted) {
                    final choice = await RestreamChoiceBottomSheet.show(
                      context,
                    );
                    if (choice == null) return;
                    _provider.setUseAntMedia(
                      choice == LiveStreamChoice.antMedia,
                    );
                    _provider.setUseRestream(false);
                    if (_provider.useAntMedia) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ant Media audio live ready'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    }
                  }
                  _provider.setLiveWithAudio(true);
                  _provider.setLiveWithVideo(false);
                  _provider.setMicExpanded(true);
                  _provider.setSelectedModeIndex(5); // Keep Live selected
                } else {
                  // User cancelled, reset to previous mode
                  _provider.setSelectedModeIndex(3); // Reset to Photo
                }
              } else {
                // Reset Live with Video and Live with Audio when switching to other modes
                _provider.setLiveWithVideo(false);
                _provider.setLiveWithAudio(false);
              }
              // Show Tag Business bottom sheet when Tag Business is selected (index 8)
              if (index == 8) {
                await TagBusinessBottomSheet.show(context);
              }
            },
            onCameraSwitchTap: () async {
              if (_liveStreamingService.isInitialized) {
                await _liveStreamingService.switchCamera();
              } else if (_provider.useDeepARCamera) {
                await DeepARService.instance.switchCamera();
              } else {
                await _cameraManager.switchCamera();
              }
              if (_provider.mainTabIndex == 3) {
                _provider.toggleLiveCameraFacing();
              }
            },
            onFlashTap: _onToggleFlash,
            isTorchOn: _provider.isTorchOn,
            useAntMedia: _provider.useAntMedia,
            onGoalTap: _onGoalTap,
          ),
        ),
      );
    }

    // Show Live tab view when Live tab is selected (but not if Live with Video/Audio is active)
    if (_provider.mainTabIndex == 3 &&
        !_provider.isLiveWithVideo &&
        !_provider.isLiveWithAudio) {
      // Figma asset fallbacks (use network if local asset missing)
      // Local asset paths (downloaded from Figma)

      // Show Live tab selection UI with sub-tabs + practice overlay and Go LIVE CTA
      return Scaffold(
        backgroundColor: AppColors.cameraBackground,
        body: Stack(
          children: [
            // Static "go live" background - no camera is opened on this
            // selection screen; the real camera preview only starts once
            // the user taps Go live.
            Positioned.fill(child: _buildLiveStartPlaceholder()),
            // Safe area content
            SafeArea(
              child: Stack(
                children: [
                  // Close button (top-left)
                  Positioned(
                    left: 16.w,
                    top: 10.h,
                    child: GestureDetector(
                      onTap: () {
                        _provider.setMainTabIndex(0); // Reset to Post tab
                      },
                      child: Container(
                        width: 40.w,
                        height: 40.h,
                        decoration: BoxDecoration(
                          color: AppColors.cameraSemiTransparentWhite23,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 20.w,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Practice mode overlay near top (title + description + Practice now)
                  if (_liveVisualSelectedIndex == 0)
                    Positioned(
                      // left: 22.w,
                      right: 10.w,
                      top: 5.h,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Text(
                          //   'Practice mode is available',
                          //   style: AppTypography.bodyLarge.copyWith(
                          //     color: Colors.white,
                          //     fontWeight: FontWeight.w600,
                          //     fontSize: 20.sp,
                          //   ),
                          // ),
                          // SizedBox(height: 8.h),
                          // Text(
                          //   'This mode is only visible to you. You’ll have 30 seconds or more to explore LIVE features.',
                          //   style: AppTypography.bodySmall.copyWith(
                          //     color: Colors.white.withOpacity(0.85),
                          //     fontSize: 12.sp,
                          //   ),
                          // ),
                          SizedBox(height: 12.h),
                          GestureDetector(
                            onTap: () async {
                              // Open practice video in an in-app WebView dialog
                              const videoUrl =
                                  'https://www.youtube.com/shorts/PL1hVDIusE4';
                              await showDialog(
                                context: context,
                                builder: (context) =>
                                    PracticeVideoDialog(videoUrl: videoUrl),
                              );
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 20.w,
                                vertical: 12.h,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(30.r),
                                color: Colors.transparent,
                              ),
                              child: Text(
                                'Practice now',
                                style: AppTypography.bodyMedium.copyWith(
                                  color: Colors.white,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Row of icon buttons (Flip, Enhance, Effects, Settings, Share) above Go LIVE
                  // if (_liveVisualSelectedIndex == 0)
                  // Positioned(
                  //   left: 15.w,
                  //   right: 22.w,
                  //   bottom: 200.h,
                  //   child: SingleChildScrollView(
                  //     scrollDirection: Axis.horizontal,
                  //     child: Row(
                  //       crossAxisAlignment: CrossAxisAlignment.center,
                  //       children: [
                  //         _liveIconButton(
                  //           flipIconUrl,
                  //           'Flip',
                  //           onTap: () async {
                  //             // Switch between primary (back) and secondary (front) camera (UI only, not sent to API)
                  //             if (_liveStreamingService.isInitialized) {
                  //               await _liveStreamingService.switchCamera();
                  //             } else if (_provider.useDeepARCamera) {
                  //               await DeepARService.instance.switchCamera();
                  //             } else {
                  //               await _cameraManager.switchCamera();
                  //             }
                  //             _provider.toggleLiveCameraFacing();
                  //           },
                  //         ),
                  //         SizedBox(width: 18.w),
                  //         _liveIconButton(
                  //           enhanceIconUrl,
                  //           'Enhance',
                  //           onTap: () {
                  //             // Open enhance/effects sheet
                  //             EffectsBottomSheet.show(context);
                  //           },
                  //         ),
                  //         SizedBox(width: 18.w),
                  //         _liveIconButton(
                  //           effectsIconUrl,
                  //           'Effects',
                  //           onTap: () async {
                  //             final EffectItem? selected =
                  //             await EffectsBottomSheet.show(context);
                  //             if (selected != null) {
                  //               await _applySelectedEffect(selected);
                  //             }
                  //           },
                  //         ),
                  //         SizedBox(width: 18.w),
                  //         _liveIconButton(
                  //           settingsIconUrl,
                  //           'Settings',
                  //           onTap: () {
                  //             LiveSettingsBottomSheet.show(
                  //               context,
                  //               provider: _provider,
                  //             );
                  //           },
                  //         ),
                  //         SizedBox(width: 18.w),
                  //         _liveIconButton(
                  //           shareIconUrl,
                  //           'Share',
                  //           onTap: () {
                  //             print("here >>>>> share ");
                  //             // Share.share('Join my live stream!');
                  //           },
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),

                  // if (_liveVisualSelectedIndex == 0)
                  // Positioned(
                  //   left: 15.w,
                  //   right: 22.w,
                  //   bottom: 200.h,
                  //   child: SingleChildScrollView(
                  //     scrollDirection: Axis.horizontal,
                  //     child: Row(
                  //       crossAxisAlignment: CrossAxisAlignment.center,
                  //       children: [
                  //         _liveIconButton(
                  //           flipIconUrl,
                  //           'Flip',
                  //           onTap: () async {
                  //             // Switch between primary (back) and secondary (front) camera (UI only, not sent to API)
                  //             if (_liveStreamingService.isInitialized) {
                  //               await _liveStreamingService.switchCamera();
                  //             } else if (_provider.useDeepARCamera) {
                  //               await DeepARService.instance.switchCamera();
                  //             } else {
                  //               await _cameraManager.switchCamera();
                  //             }
                  //             _provider.toggleLiveCameraFacing();
                  //           },
                  //         ),
                  //         SizedBox(width: 18.w),
                  //         _liveIconButton(
                  //           enhanceIconUrl,
                  //           'Enhance',
                  //           onTap: () {
                  //             // Open enhance/effects sheet
                  //             EffectsBottomSheet.show(context);
                  //           },
                  //         ),
                  //         SizedBox(width: 18.w),
                  //         _liveIconButton(
                  //           effectsIconUrl,
                  //           'Effects',
                  //           onTap: () async {
                  //             final EffectItem? selected =
                  //             await EffectsBottomSheet.show(context);
                  //             if (selected != null) {
                  //               await _applySelectedEffect(selected);
                  //             }
                  //           },
                  //         ),
                  //         SizedBox(width: 18.w),
                  //         _liveIconButton(
                  //           settingsIconUrl,
                  //           'Settings',
                  //           onTap: () {
                  //             LiveSettingsBottomSheet.show(
                  //               context,
                  //               provider: _provider,
                  //             );
                  //           },
                  //         ),
                  //         SizedBox(width: 18.w),
                  //         _liveIconButton(
                  //           shareIconUrl,
                  //           'Share',
                  //           onTap: () {
                  //             // print("or here >>>>");
                  //             // Share.share('Join my live stream!');
                  //             LiveShareBottomSheet.show(
                  //               context,
                  //               shareText: "liveUrl",
                  //               liveId: "",
                  //               title: "Live Stream",
                  //             );
                  //           },
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                  if (_liveVisualSelectedIndex == 1)
                    Positioned.fill(
                      child: SafeArea(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(0.w, 0.h, 0.w, 220.h),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xff1A1A1A),
                              borderRadius: BorderRadius.only(
                                bottomRight: Radius.circular(45),
                                bottomLeft: Radius.circular(45),
                              ),
                            ),
                            child: Column(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    _provider.setMainTabIndex(
                                      0,
                                    ); // Reset to Post tab
                                  },
                                  child: Align(
                                    alignment: AlignmentGeometry.topLeft,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18.0,
                                        vertical: 20,
                                      ),
                                      child: Container(
                                        width: 40.w,
                                        height: 40.h,
                                        decoration: BoxDecoration(
                                          color: AppColors
                                              .cameraSemiTransparentWhite23,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: 20.w,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                SizedBox(height: 16.h),

                                //----------------------------------
                                // MIC
                                //----------------------------------
                                Container(
                                  width: 130.w,
                                  height: 130.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: .08),
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: 104.w,
                                      height: 104.w,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white.withValues(
                                          alpha: .12,
                                        ),
                                      ),
                                      child: Center(
                                        child: Container(
                                          width: 78.w,
                                          height: 78.w,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Padding(
                                            padding: EdgeInsets.all(12.w),
                                            child: Image.asset(
                                              "assets/icons/live/mic.webp",
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                SizedBox(height: 24.h),

                                //----------------------------------
                                // TITLE
                                //----------------------------------
                                Text(
                                  "Go LIVE with audio",
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.sora(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                    height: 1,
                                    letterSpacing: 0,
                                  ),
                                ),

                                SizedBox(height: 18.h),

                                //----------------------------------
                                // DESCRIPTION
                                //----------------------------------
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                  ),
                                  child: Text(
                                    "Listeners will only listen to your audio.No camera access required.",
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.sora(
                                      fontSize: 16.sp,
                                      color: const Color(0xff8F8F8F),
                                      fontWeight: FontWeight.w400,
                                      height: 1.45,
                                    ),
                                  ),
                                ),

                                // const Spacer(),

                                //----------------------------------
                                // SETTINGS + SHARE
                                //----------------------------------

                                // Row(
                                //   mainAxisAlignment: MainAxisAlignment.center,
                                //   children: [
                                //
                                //     Column(
                                //       children: [
                                //
                                //         GestureDetector(
                                //           onTap: () {
                                //             LiveSettingsBottomSheet.show(
                                //               context,
                                //               provider: _provider,
                                //             );
                                //           },
                                //           child: Container(
                                //             width: 64.w,
                                //             height: 64.w,
                                //             decoration: BoxDecoration(
                                //               color: const Color(0xff2D2D2D),
                                //               shape: BoxShape.circle,
                                //               border: Border.all(
                                //                 color: Colors.white10,
                                //               ),
                                //             ),
                                //             child: Center(
                                //               child: Image.asset(
                                //                 settingsIconUrl,
                                //                 width: 26.w,
                                //                 height: 26.w,
                                //               ),
                                //             ),
                                //           ),
                                //         ),
                                //
                                //         SizedBox(height: 12.h),
                                //
                                //         Text(
                                //           "Settings",
                                //           style: GoogleFonts.sora(
                                //             color: Colors.white,
                                //             fontSize: 16.sp,
                                //             fontWeight: FontWeight.w400,
                                //           ),
                                //         ),
                                //       ],
                                //     ),
                                //
                                //     SizedBox(width: 42.w),
                                //
                                //     Column(
                                //       children: [
                                //
                                //         GestureDetector(
                                //           onTap: () {
                                //             Share.share("Join my live stream!");
                                //           },
                                //           child: Container(
                                //             width: 64.w,
                                //             height: 64.w,
                                //             decoration: BoxDecoration(
                                //               color: const Color(0xff2D2D2D),
                                //               shape: BoxShape.circle,
                                //               border: Border.all(
                                //                 color: Colors.white10,
                                //               ),
                                //             ),
                                //             child: Center(
                                //               child: Image.asset(
                                //                 shareIconUrl,
                                //                 width: 26.w,
                                //                 height: 26.w,
                                //               ),
                                //             ),
                                //           ),
                                //         ),
                                //
                                //         SizedBox(height: 12.h),
                                //
                                //         Text(
                                //           "Share",
                                //           style: GoogleFonts.sora(
                                //             color: Colors.white,
                                //             fontSize: 16.sp,
                                //             fontWeight: FontWeight.w400,
                                //           ),
                                //         ),
                                //       ],
                                //     ),
                                //   ],
                                // ),

                                // SizedBox(height: 26.h),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                  Positioned(
                    left: 12.w,
                    right: 12.w,
                    bottom: 130.h,
                    child: GestureDetector(
                      onTap: () async {
                        if (_provider.isLiveWithVideo ||
                            _provider.isLiveWithAudio) {
                          await _startLiveForSelectedTab();
                          return;
                        }

                        final visualVideoSelected =
                            _liveVisualSelectedIndex == 0;

                        // await _startLiveForSelectedTab(
                        //   forceVideo: visualVideoSelected,
                        // );
                        await LivePlatformBottomSheet.show(
                          context,
                          onGoLive: () async {
                            await _startLiveForSelectedTab(
                              forceVideo: visualVideoSelected,
                            );
                          },
                        );
                      },
                      child: Container(
                        height: 52.h,
                        padding: EdgeInsets.symmetric(
                          horizontal: 20.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x66F44336), // 40% opacity
                          borderRadius: BorderRadius.circular(30.r),
                          border: Border.all(
                            color: const Color(0xFFF44336),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 8.w,
                              height: 8.w,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              'Go live',
                              style: AppTypography.bodyLarge.copyWith(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Live sub-tabs (Live with Video, Live with Audio only) - show selection state
                  Positioned(
                    left: 12.w,
                    right: 12.w,
                    bottom: 64.h,
                    child: Container(
                      height: 52.h,
                      // padding: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFF171717),
                        borderRadius: BorderRadius.circular(30.r),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildLiveSubTab(
                              'Live with video',
                              Icons.videocam_outlined,
                              _liveVisualSelectedIndex == 0,
                              () {
                                setState(() {
                                  _liveVisualSelectedIndex = 0;
                                });
                              },
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: _buildLiveSubTab(
                              'Audio only',
                              Icons.mic_none_rounded,
                              _liveVisualSelectedIndex == 1,
                              () {
                                setState(() {
                                  _liveVisualSelectedIndex = 1;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Main tab bar
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SocialMainTabBar(
                      selectedIndex: _provider.mainTabIndex,
                      // onTabTap: (index) {
                      //   _provider.setMainTabIndex(index);
                      // },
                      onTabTap: (index) {
                        _provider.setMainTabIndex(index);

                        switch (index) {
                          case 0:
                            // POST
                            break;

                          case 1:
                            // TEMPLATES
                            break;

                          case 2:
                            // CHALLENGES
                            break;

                          case 3:
                            // LIVE
                            // Live tab - show sub-tabs for live with video/audio
                            break;
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Show Live with Audio view when Live with Audio mode is active
    if (_provider.isLiveWithAudio) {
      final profileProvider = Provider.of<ProfileProvider>(
        context,
        listen: false,
      );
      final userImageUrl = profileProvider.userProfile?.userImage;

      return ListenableBuilder(
        listenable: _liveStreamingService,
        builder: (context, _) => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            _handleLiveAudioCloseOrEnd();
          },
          child: SocialLiveWithAudioView(
            titleController: _provider.liveTitleController,
            isMicExpanded: _provider.isMicExpanded,
            selectedFriends: _provider.selectedFriends,
            isStartingLive: _provider.isStartingLive,
            profileImageUrl: userImageUrl,
            commentManager: _liveStreamingManager.commentManager,
            socialMediaLiveId: _liveStreamingService.currentLiveId,
            liveMongoId: _liveStreamingService.currentLiveMongoId,
            audienceCount: _liveStreamingService.audienceCount,
            onRemoveFriend: (index) {
              _provider.removeFriend(index);
            },
            onToggleMic: () {
              _provider.toggleMicExpanded();
            },
            onMusicTap: () async {
              final song = await AddSongBottomSheet.show(context);
              if (song != null) {
                _provider.setSelectedSong(song);
              }
            },
            // onClose: _handleLiveVideoCloseOrEnd,
            onShareTap: _handleShareLive,
            onClose: () async {
              await _handleLiveAudioCloseOrEnd();
            },
            onBringFriendsTap: () async {
              final liveProvider = context.read<SocialMediaLiveProvider>();

              final invited = await BringFriendsV2BottomSheet.show(
                context,
                liveId: _liveStreamingService.currentLiveMongoId ?? '',
                provider: liveProvider,
              );

              if (invited == true) {
                liveProvider.getInviteGuestList(
                  liveId: _liveStreamingService.currentLiveMongoId ?? '',
                );
              }
            },
            onRecordTap: () async {
              // Handle record action for live audio (Agora or Ant Media)
              if (_provider.isRecording) {
                await _handleLiveAudioCloseOrEnd();
              } else {
                await _startAudioLiveStreaming();
              }
            },
            isRecording: _provider.isRecording,
            recordingDuration: _provider.recordingDuration,
            selectedModeIndex: _provider.selectedModeIndex,
            modeLabels: modeLabels,
            onModeTap: (index) async {
              _provider.setSelectedModeIndex(index);
              // Stop recording if switching modes
              if (_provider.isRecording) {
                _stopRecording();
              }
              // Navigate to Audio Record page when Audio mode is selected (index 6)
              if (index == 6) {
                context.push(AppRoutes.socialAudioRecord);
              }
              // Show Live options bottom sheet when Live is clicked (index 5)
              if (index == 5) {
                final option = await LiveOptionsBottomSheet.show(context);
                if (option == LiveOptionType.video) {
                  // Check camera + microphone permission (no request - use PermissionHelper)
                  if (!mounted) return;
                  final hasCameraAndMic = await PermissionHelper.instance
                      .checkCameraAndMicForFeature(
                        context,
                        featureName: 'live streaming',
                      );
                  if (!hasCameraAndMic) return;
                  // Ask if user wants to use Agora or Ant Media
                  if (mounted) {
                    final choice = await RestreamChoiceBottomSheet.show(
                      context,
                    );
                    if (choice == null) return; // User cancelled

                    _provider.setUseAntMedia(
                      choice == LiveStreamChoice.antMedia,
                    );
                    _provider.setUseRestream(false);

                    if (_provider.useAntMedia) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Connecting to Ant Media...'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    } else {
                      _restreamService.clear();
                    }
                  }

                  // Initialize Agora when not using Ant Media
                  if (!_provider.useAntMedia &&
                      !_liveStreamingService.isInitialized) {
                    try {
                      await _liveStreamingService.initialize();
                      await _liveStreamingService.ensureVideoPreview(
                        useFrontCamera: _provider.liveUseFrontCamera,
                      );
                    } catch (e) {
                      debugPrint('Failed to initialize Agora: $e');
                    }
                  }

                  // Set Live with Video mode
                  _provider.setLiveWithVideo(true);
                  _provider.setLiveWithAudio(false);
                  _provider.setSelectedModeIndex(5); // Keep Live selected
                } else if (option == LiveOptionType.audio) {
                  // Ask if user wants Agora or Ant Media (same as video)
                  if (mounted) {
                    final choice = await RestreamChoiceBottomSheet.show(
                      context,
                    );
                    if (choice == null) return;
                    _provider.setUseAntMedia(
                      choice == LiveStreamChoice.antMedia,
                    );
                    _provider.setUseRestream(false);
                    if (_provider.useAntMedia) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ant Media audio live ready'),
                          duration: Duration(seconds: 1),
                        ),
                      );
                    }
                  }
                  _provider.setLiveWithAudio(true);
                  _provider.setLiveWithVideo(false);
                  _provider.setMicExpanded(true);
                  _provider.setSelectedModeIndex(5); // Keep Live selected
                } else {
                  // User cancelled, reset to previous mode
                  _provider.setSelectedModeIndex(3); // Reset to Photo
                }
              } else {
                // Reset Live with Video and Live with Audio when switching to other modes
                _provider.setLiveWithVideo(false);
                _provider.setLiveWithAudio(false);
              }
              // Show Tag Business bottom sheet when Tag Business is selected (index 8)
              if (index == 8) {
                await TagBusinessBottomSheet.show(context);
              }
            },
            onGoalTap: _onGoalTap,
            onMoreTap: () {
              LiveSettingsBottomSheet.show(
                context,
                provider: _provider,
                liveProvider: context.read<SocialMediaLiveProvider>(),
                liveId: _liveStreamingService.currentLiveMongoId.toString(),
              );
            },
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.cameraBackground,
      body: Container(
        color: AppColors.cameraBackground,
        child: Stack(
          children: [
            // RepaintBoundary should only wrap camera preview and content overlays (text overlays)
            // This ensures UI controls are NOT captured in photos
            RepaintBoundary(
              key: _previewKey,
              child: Stack(
                children: [
                  // Camera / background layer - AR view, DeepAR, or normal camera
                  if (_provider.isArModeActive)
                    _arViewReady
                        ? Positioned.fill(
                            child: SocialArCameraView(
                              key: _arCameraViewKey,
                              selectedObjectUrl:
                                  _provider.selectedArObject?.objectUrl,
                              onInitFailed: _onArObjectModeFailed,
                            ),
                          )
                        : const Positioned.fill(
                            child: ColoredBox(color: Colors.black),
                          )
                  else if (_provider.useDeepARCamera &&
                      _provider.selectedEffect != null)
                    // DeepAR camera with AR effects
                    Positioned.fill(
                      child: DeepARCameraWidget(
                        key: ValueKey('deepar_session_$_deepARSession'),
                        initialEffect: _provider.selectedEffect!.id,
                        onInitialized: () {
                          debugPrint('DeepAR camera initialized');
                          _onDeepARCameraReady();
                        },
                        onError: (error) {
                          debugPrint('DeepAR error: $error');
                          // Fall back to normal camera on error
                          _provider.setUseDeepARCamera(false);
                          unawaited(() async {
                            await _disposeDeepARCamera();
                            await _maybeReinitCameraAfterArMode(force: true);
                          }());
                        },
                      ),
                    )
                  else
                    // Normal camera (CameraController for both photo and video)
                    Positioned.fill(
                      child: SocialCameraBackground(
                        isPhotoMode: _provider.selectedModeIndex == 3,
                        isVideoMode:
                            _provider.selectedModeIndex == 4 ||
                            _provider.selectedModeIndex == 0 ||
                            _provider.selectedModeIndex == 1,
                        hasCameraPermission: _cameraManager.hasCameraPermission,
                        cameraController: _cameraManager.cameraController,
                        backgroundImagePath: _getBackgroundImage(),
                      ),
                    ),

                  // Text overlays are now rendered directly onto the image during capture
                  // No need to include them in RepaintBoundary anymore
                ],
              ),
            ),
            // All UI controls are OUTSIDE RepaintBoundary so they won't be captured
            _buildUiControlsStack(context),
            // Loader when switching between camera and AR mode, or when AR view is loading
            if (_isCameraSwitching ||
                (_provider.isArModeActive && !_arViewReady))
              Positioned.fill(
                child: Container(
                  color: Colors.black54,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ThemedLoader(useLightColor: true),
                        SizedBox(height: 16.h),
                        Text(
                          _provider.isArModeActive && !_arViewReady
                              ? 'Loading AR...'
                              : 'Switching camera...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Dialog widget that shows a YouTube video in an in-app WebView.
class PracticeVideoDialog extends StatefulWidget {
  const PracticeVideoDialog({super.key, required this.videoUrl});

  final String videoUrl;

  @override
  State<PracticeVideoDialog> createState() => _PracticeVideoDialogState();
}

class _PracticeVideoDialogState extends State<PracticeVideoDialog> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.videoUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 24.h),
      backgroundColor: Colors.black,
      child: SizedBox(
        height: 540.h,
        child: Column(
          children: [
            // Header with close button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
              child: Row(
                children: [
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 36.w,
                      height: 36.w,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.close, color: Colors.white, size: 20.w),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: WebViewWidget(controller: _controller),
              ),
            ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }
}

/// Loading dialog shown while processing video
class _VideoProcessingLoadingDialog extends StatelessWidget {
  const _VideoProcessingLoadingDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(horizontal: 40.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Loading GIF
          Image.asset(
            'assets/gif/loading.gif',
            width: 250.w,
            height: 250.w,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              // Fallback to circular progress indicator if GIF fails to load
              return SizedBox(
                width: 250.w,
                height: 250.w,
                child: Center(child: ThemedLoader(useLightColor: true)),
              );
            },
          ),
          SizedBox(height: 20.h),
          Text(
            'Processing video...',
            style: GoogleFonts.poppins(
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
