import 'dart:async';
import 'dart:convert';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mr_amani_customer_app/core/constants/app_constants.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/widgets/bottom_sheets/share_reel_bottom_sheet.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/widgets/create_post_music_player_bar.dart';
import 'package:mr_amani_customer_app/core/services/audius_service.dart';
import 'package:mr_amani_customer_app/core/services/global_feed_playback.dart';
import 'package:mr_amani_customer_app/core/utils/audio_post_utils.dart';
import 'package:mr_amani_customer_app/core/utils/location_address_formatter.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/story_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/story_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'package:dio/dio.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:mr_amani_customer_app/core/utils/watermark_util.dart';
import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
import 'package:mr_amani_customer_app/core/widgets/user_initials_avatar.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
import 'package:mr_amani_customer_app/core/widgets/download_progress_overlay.dart';
import 'package:url_launcher/url_launcher.dart';

/// Data class to hold a user's stories
class UserStoryGroup {
  const UserStoryGroup({
    required this.userId,
    required this.userName,
    required this.userImage,
    required this.stories,
  });

  final int userId;
  final String userName;
  final String userImage;
  final List<StoryModel> stories;
}

/// Story view page that displays stories with auto-progress like Instagram
/// Supports viewing multiple users' stories in sequence
class StoryViewPage extends StatefulWidget {
  const StoryViewPage({
    super.key,
    required this.stories,
    this.initialIndex = 0,
    this.creatorName,
    this.creatorImage,
    this.allUserStories,
    this.initialUserIndex = 0,
  });

  /// Single user's stories (legacy support)
  final List<StoryModel> stories;
  final int initialIndex;
  final String? creatorName;
  final String? creatorImage;

  /// All users' stories for continuous viewing
  final List<UserStoryGroup>? allUserStories;
  final int initialUserIndex;

  @override
  State<StoryViewPage> createState() => _StoryViewPageState();
}

String _parseNameFirst(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  return parts.isNotEmpty ? parts.first : '';
}

String _parseNameLast(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  return parts.length > 1 ? parts.sublist(1).join(' ') : '';
}

class _StoryViewPageState extends State<StoryViewPage>
    with SingleTickerProviderStateMixin {
  late PageController _userPageController;
  late AnimationController _progressController;

  int _currentUserIndex = 0;
  int _currentStoryIndex = 0;
  bool _isPaused = false;
  int? _currentUserId;

  late List<UserStoryGroup> _allUserStories;

  static const Duration _storyDuration = Duration(seconds: 5);

  // Music playback
  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudiusService _audiusService = AudiusService.instance;
  bool _isMusicInitialized = false;
  Duration _activeStoryDuration = _storyDuration;
  StreamSubscription<PlayerState>? _audioPlayerStateSub;

  // Media loading states
  bool _isMediaLoaded = false;
  bool _isMusicReady = false;

  // final List<String> reactions = ["❤️", "😂", "😮", "😢", "👏"];

  final List<String> reactions = [
    "❤️", // love
    "😂", // haha
    "😮", // wow
    "😢", // sad
    "👏", // clap
    "🔥", // fire (very popular)
    "😍", // love eyes
    "👍", // like
  ];
  @override
  void initState() {
    super.initState();
    unawaited(GlobalFeedPlayback.suspendHomeFeed());

    debugPrint(
      'StoryViewPage.initState: allUserStories = ${widget.allUserStories?.length ?? 0}',
    );
    debugPrint('StoryViewPage.initState: stories = ${widget.stories.length}');
    debugPrint(
      'StoryViewPage.initState: initialUserIndex = ${widget.initialUserIndex}',
    );

    // Build user stories list
    if (widget.allUserStories != null && widget.allUserStories!.isNotEmpty) {
      _allUserStories = widget.allUserStories!
          .map(
            (group) => UserStoryGroup(
              userId: group.userId,
              userName: group.userName,
              userImage: group.userImage,
              stories: StoryModel.filterForViewer(group.stories),
            ),
          )
          .where((group) => group.stories.isNotEmpty)
          .toList();
      _currentUserIndex = widget.initialUserIndex;
      debugPrint(
        'StoryViewPage.initState: Using allUserStories with ${_allUserStories.length} users',
      );
    } else if (widget.stories.isNotEmpty) {
      // Legacy mode - single user's stories
      _allUserStories = [
        UserStoryGroup(
          userId: widget.stories.first.creator?.userId ?? 0,
          userName:
              widget.creatorName ??
              widget.stories.first.creator?.fullName ??
              'Unknown',
          userImage:
              widget.creatorImage ??
              widget.stories.first.creator?.userImage ??
              '',
          stories: StoryModel.filterForViewer(widget.stories),
        ),
      ];
      _currentUserIndex = 0;
      debugPrint('StoryViewPage.initState: Using legacy mode with single user');
    } else {
      _allUserStories = [];
      debugPrint('StoryViewPage.initState: No stories available');
    }

    _currentStoryIndex = widget.initialIndex;
    _userPageController = PageController(initialPage: _currentUserIndex);
    _progressController = AnimationController(
      vsync: this,
      duration: _storyDuration,
    )..addStatusListener(_onProgressComplete);

    // Don't start timer yet - wait for media and music to load
    // Timer will start when onMediaLoaded callback is triggered

    _loadCurrentUserId();
    // Music will be initialized after media is loaded via onMediaLoaded callback
  }

  /// Load current user ID from JWT token
  Future<void> _loadCurrentUserId() async {
    try {
      final token = await TokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        final parts = token.split('.');
        if (parts.length == 3) {
          final payload = parts[1];
          String normalizedPayload = payload;
          switch (payload.length % 4) {
            case 1:
              normalizedPayload += '===';
              break;
            case 2:
              normalizedPayload += '==';
              break;
            case 3:
              normalizedPayload += '=';
              break;
          }
          final base64Decoded = base64.decode(normalizedPayload);
          final decodedString = utf8.decode(base64Decoded);
          final payloadMap = json.decode(decodedString) as Map<String, dynamic>;
          final userId = payloadMap['user_id'] as int?;
          if (mounted) {
            setState(() {
              _currentUserId = userId;
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading user ID: $e');
    }
  }

  bool _canDownloadStory(StoryModel story) {
    if (story.allowUserToDownload) return true;
    final userId = _currentUserId;
    return userId != null && story.isOwnedBy(userId);
  }

  @override
  void deactivate() {
    // Stop audio when navigating away (e.g. push user profile, share)
    _audioPlayer.stop();
    super.deactivate();
  }

  @override
  void dispose() {
    _cancelAudioStoryListeners();
    _progressController.dispose();
    _userPageController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _cancelAudioStoryListeners() {
    _audioPlayerStateSub?.cancel();
    _audioPlayerStateSub = null;
  }

  Future<Duration> _resolveVoiceStoryDuration() async {
    var duration = _audioPlayer.duration;
    if (duration != null && duration.inMilliseconds > 0) {
      return duration;
    }
    try {
      duration = await _audioPlayer.durationStream
          .firstWhere((d) => d != null && d.inMilliseconds > 0)
          .timeout(const Duration(seconds: 8), onTimeout: () => _storyDuration);
    } catch (_) {
      duration = _storyDuration;
    }
    if (duration == null || duration.inMilliseconds <= 0) {
      return _storyDuration;
    }
    return duration;
  }

  bool _playsAsAudioStory(StoryModel? story) {
    if (story == null) return false;
    return story.isAudioStory ||
        (story.audioPlaybackUrl != null &&
            !story.hasVideo &&
            (story.displayImage.isEmpty ||
                story.postType?.trim().toLowerCase() == 'audio'));
  }

  void _listenForVoiceStoryCompletion() {
    _audioPlayerStateSub?.cancel();
    _audioPlayerStateSub = _audioPlayer.playerStateStream.listen((state) {
      if (!mounted || _isPaused) return;
      if (state.processingState == ProcessingState.completed) {
        _goToNextStory();
      }
    });
  }

  List<StoryModel> get _currentUserStories {
    if (_currentUserIndex >= _allUserStories.length) return [];
    return _allUserStories[_currentUserIndex].stories;
  }

  UserStoryGroup? get _currentUser {
    if (_currentUserIndex >= _allUserStories.length) return null;
    return _allUserStories[_currentUserIndex];
  }

  StoryModel? get _currentStory {
    final stories = _currentUserStories;
    if (_currentStoryIndex >= stories.length) return null;
    return stories[_currentStoryIndex];
  }

  bool get _isCurrentStoryVideo => _currentStory?.hasVideo ?? false;

  /// Initialize music playback for current story
  Future<void> _initializeMusic() async {
    final currentStory = _currentStory;
    if (currentStory == null) {
      // Stop music if no story
      _stopMusic();
      _isMusicReady = true; // No music needed, so ready
      _checkAndStartTimer();
      return;
    }

    // Reset music ready state
    _isMusicReady = false;

    // Stop any currently playing music first
    await _audioPlayer.stop();
    _isMusicInitialized = false;

    // Recorded audio story: play full voice clip from Songs (or legacy VideoUrl).
    if (_playsAsAudioStory(currentStory)) {
      try {
        _cancelAudioStoryListeners();
        await _audioPlayer.stop();
        final session = await AudioSession.instance;
        await session.configure(
          const AudioSessionConfiguration(
            avAudioSessionCategory: AVAudioSessionCategory.playback,
            avAudioSessionCategoryOptions:
                AVAudioSessionCategoryOptions.mixWithOthers,
            avAudioSessionMode: AVAudioSessionMode.defaultMode,
            avAudioSessionRouteSharingPolicy:
                AVAudioSessionRouteSharingPolicy.defaultPolicy,
            avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.none,
            androidAudioAttributes: AndroidAudioAttributes(
              contentType: AndroidAudioContentType.music,
              flags: AndroidAudioFlags.none,
              usage: AndroidAudioUsage.media,
            ),
            androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
            androidWillPauseWhenDucked: false,
          ),
        );

        final audioUrl = currentStory.audioPlaybackUrl;
        if (audioUrl == null || audioUrl.isEmpty) {
          _isMusicInitialized = false;
          _isMusicReady = true;
          _activeStoryDuration = _storyDuration;
          _checkAndStartTimer();
          return;
        }

        if (audioUrl.startsWith('/') || audioUrl.startsWith('file://')) {
          final path = audioUrl.startsWith('file://')
              ? Uri.parse(audioUrl).path
              : audioUrl;
          await _audioPlayer.setFilePath(path);
        } else {
          await _audioPlayer.setUrl(audioUrl);
        }
        await _audioPlayer.setLoopMode(LoopMode.off);
        _isMusicInitialized = true;

        await _audioPlayer.playerStateStream
            .firstWhere(
              (state) => state.processingState == ProcessingState.ready,
              orElse: () => _audioPlayer.playerState,
            )
            .timeout(
              const Duration(seconds: 8),
              onTimeout: () => _audioPlayer.playerState,
            );

        _activeStoryDuration = await _resolveVoiceStoryDuration();
        _listenForVoiceStoryCompletion();

        if (!_isPaused) {
          await _audioPlayer.play();
        }

        _isMusicReady = true;
        _checkAndStartTimer();
      } catch (e) {
        debugPrint('Error initializing audio story: $e');
        _isMusicInitialized = false;
        _isMusicReady = true;
        _activeStoryDuration = _storyDuration;
        _checkAndStartTimer();
      }
      return;
    }

    // Only initialize music if this story has a trackId
    if (currentStory.trackId == null || currentStory.trackId!.isEmpty) {
      _isMusicReady = true; // No music needed, so ready
      _checkAndStartTimer();
      return;
    }

    try {
      // Stop any currently playing music
      await _audioPlayer.stop();

      // Configure audio session to allow music to play alongside video
      final session = await AudioSession.instance;
      await session.configure(
        const AudioSessionConfiguration(
          avAudioSessionCategory: AVAudioSessionCategory.playback,
          avAudioSessionCategoryOptions:
              AVAudioSessionCategoryOptions.mixWithOthers,
          avAudioSessionMode: AVAudioSessionMode.defaultMode,
          avAudioSessionRouteSharingPolicy:
              AVAudioSessionRouteSharingPolicy.defaultPolicy,
          avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.none,
          androidAudioAttributes: AndroidAudioAttributes(
            contentType: AndroidAudioContentType.music,
            flags: AndroidAudioFlags.none,
            usage: AndroidAudioUsage.media,
          ),
          androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
          androidWillPauseWhenDucked: false,
        ),
      );

      // Get stream URL from Audius service
      final streamUrl = _audiusService.getStreamUrl(currentStory.trackId!);

      // Set audio source
      await _audioPlayer.setUrl(streamUrl);
      _audioPlayer.setLoopMode(LoopMode.one);
      _isMusicInitialized = true;

      // Wait for music to be ready (buffered), with timeout so story timer can start
      await _audioPlayer.playerStateStream
          .firstWhere(
            (state) => state.processingState == ProcessingState.ready,
            orElse: () => _audioPlayer.playerState,
          )
          .timeout(
            const Duration(seconds: 8),
            onTimeout: () => _audioPlayer.playerState,
          );

      // Play music if story is not paused
      if (!_isPaused) {
        await _audioPlayer.play();
        debugPrint('_initializeMusic: Music started playing');
      }

      // Mark music as ready
      _isMusicReady = true;

      // Check if we can start timer now (after music has started playing)
      _checkAndStartTimer();
    } catch (e) {
      debugPrint('Error initializing music: $e');
      _isMusicInitialized = false;
      _isMusicReady = true; // Mark as ready even on error to not block timer
      _checkAndStartTimer();
    }
  }

  /// Stop music playback
  Future<void> _stopMusic() async {
    if (_isMusicInitialized) {
      await _audioPlayer.stop();
      _isMusicInitialized = false;
    }
  }

  void _startStoryTimer() {
    // Don't start timer until media and music (if applicable) are loaded
    _checkAndStartTimer();
  }

  /// Check if media and music are ready, then start timer
  void _checkAndStartTimer() {
    final currentStory = _currentStory;
    if (currentStory == null) return;

    // Check if we need to wait for music / voice audio
    final needsMusic =
        _playsAsAudioStory(currentStory) ||
        (currentStory.trackId != null && currentStory.trackId!.isNotEmpty);
    final musicReady = !needsMusic || _isMusicReady;

    // Only start timer when media is loaded and music is ready (if needed)
    // if (_isMediaLoaded && musicReady) {
    //   // Use 5-second timer for ALL stories (both video and image)
    //   _progressController.duration = _storyDuration;
    //   // Reset controller to ensure it starts from 0
    //   _progressController.reset();
    //   _progressController.forward();
    //   debugPrint(
    //     '_checkAndStartTimer: Started 5-second story timer for ${_isCurrentStoryVideo ? "video" : "image"} story',
    //   );
    // }
    if (_isMediaLoaded && musicReady) {
      // ❌ DO NOT start if paused
      if (_isPaused) {
        debugPrint("_checkAndStartTimer: BLOCKED (paused)");
        return;
      }

      final duration = _playsAsAudioStory(currentStory)
          ? _activeStoryDuration
          : _storyDuration;
      _progressController.duration = duration;
      _progressController.reset();

      if (!_progressController.isAnimating) {
        _progressController.forward();
      }
      debugPrint(
        '_checkAndStartTimer: STARTED duration=${duration.inMilliseconds}ms',
      );
    } else {
      debugPrint(
        '_checkAndStartTimer: Waiting for media (loaded: $_isMediaLoaded) and music (ready: $musicReady, needs: $needsMusic)',
      );
    }
  }

  void _onVideoInitialized(Duration duration) {
    debugPrint(
      '_onVideoInitialized: Video duration = $duration, but using 5-second timer for progress bar',
    );
    // Note: We don't set progress controller duration here anymore
    // All stories use the 5-second fixed timer
    // Ensure music continues playing when video starts
    // Use a small delay to ensure video has started, then resume music
    if (_isMusicInitialized && !_isPaused) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted && _isMusicInitialized && !_isPaused) {
          _audioPlayer.play();
        }
      });
    }
  }

  void _onVideoComplete() {
    debugPrint(
      '_onVideoComplete: Video finished, but 5-second timer controls progression',
    );
    // _goToNextStory(); // Commented out since we use timer-based progression
  }

  void _onProgressComplete(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      if (_isPaused) {
        debugPrint("⛔ BLOCK NEXT (paused)");
        return;
      }

      // Voice stories advance when playback ends (avoids double-skip).
      if (_playsAsAudioStory(_currentStory)) return;

      _goToNextStory();
    }
  }

  void _goToNextStory() {
    final currentStories = _currentUserStories;

    debugPrint(
      '_goToNextStory: currentStoryIndex=$_currentStoryIndex, totalStories=${currentStories.length}, currentUserIndex=$_currentUserIndex, totalUsers=${_allUserStories.length}',
    );

    // Stop current music before switching
    _cancelAudioStoryListeners();
    _stopMusic();
    _activeStoryDuration = _storyDuration;
    // Reset media loading states
    _isMediaLoaded = false;
    _isMusicReady = false;

    if (_currentStoryIndex < currentStories.length - 1) {
      // Go to next story of current user
      setState(() {
        _currentStoryIndex++;
      });
      debugPrint('_goToNextStory: Moving to next story: $_currentStoryIndex');
      // Reset progress controller - timer will start when media is ready
      _progressController.reset();
      _startStoryTimer();
    } else {
      // Current user's stories finished, go to next user
      debugPrint(
        '_goToNextStory: Last story of user $_currentUserIndex, going to next user',
      );
      _goToNextUser();
    }
  }

  void _goToPreviousStory() {
    _cancelAudioStoryListeners();
    _stopMusic();
    _activeStoryDuration = _storyDuration;
    _isMediaLoaded = false;
    _isMusicReady = false;

    if (_currentStoryIndex > 0) {
      // Go to previous story of current user
      setState(() {
        _currentStoryIndex--;
      });
      // Reset progress controller - timer will start when media is ready
      _progressController.reset();
      _startStoryTimer();
    } else {
      // At first story, go to previous user
      _goToPreviousUser();
    }
  }

  void _goToNextUser() {
    // Stop current music before switching
    _stopMusic();
    // Reset media loading states
    _isMediaLoaded = false;
    _isMusicReady = false;

    if (_currentUserIndex < _allUserStories.length - 1) {
      debugPrint(
        '_goToNextUser: Moving from user $_currentUserIndex to ${_currentUserIndex + 1}',
      );
      setState(() {
        _currentUserIndex++;
        _currentStoryIndex = 0;
      });
      // Reset progress controller - timer will start when media is ready
      _progressController.reset();
      _startStoryTimer();
      debugPrint(
        '_goToNextUser: Waiting for media to load for user $_currentUserIndex, story 0',
      );
    } else {
      // Last user's last story - exit
      debugPrint('_goToNextUser: Last user reached, exiting stories');
      _exitStories();
    }
  }

  void _goToPreviousUser() {
    // Stop current music before switching
    _stopMusic();
    // Reset media loading states
    _isMediaLoaded = false;
    _isMusicReady = false;

    if (_currentUserIndex > 0) {
      final previousUserStories =
          _allUserStories[_currentUserIndex - 1].stories;
      debugPrint(
        '_goToPreviousUser: Moving from user $_currentUserIndex to ${_currentUserIndex - 1}',
      );
      setState(() {
        _currentUserIndex--;
        _currentStoryIndex =
            previousUserStories.length - 1; // Go to last story of previous user
      });
      // Reset progress controller - timer will start when media is ready
      _progressController.reset();
      _startStoryTimer();
    }
  }

  void _exitStories() {
    // Stop music before exiting
    _stopMusic();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _onTapDown(TapDownDetails details) {
    _progressController.stop();
    if (_isMusicInitialized) {
      _audioPlayer.pause();
    }
    setState(() {
      _isPaused = true;
    });
  }

  void _onTapUp(TapUpDetails details) {
    final screenWidth = MediaQuery.of(context).size.width;
    final tapX = details.globalPosition.dx;

    if (tapX < screenWidth / 3) {
      // Tap on left third - go to previous
      setState(() {
        _isPaused = false;
      });
      _goToPreviousStory();
    } else if (tapX > screenWidth * 2 / 3) {
      // Tap on right third - go to next
      setState(() {
        _isPaused = false;
      });
      _goToNextStory();
    } else {
      // Tap in middle - resume
      setState(() {
        _isPaused = false;
      });
      _progressController.forward();
      if (_isMusicInitialized) {
        _audioPlayer.play();
      }
    }
  }

  void _onLongPressStart(LongPressStartDetails details) {
    _progressController.stop();
    if (_isMusicInitialized) {
      _audioPlayer.pause();
    }
    setState(() {
      _isPaused = true;
    });
  }

  void _onLongPressEnd(LongPressEndDetails details) {
    setState(() {
      _isPaused = false;
    });
    _progressController.forward();
    if (_isMusicInitialized) {
      _audioPlayer.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_allUserStories.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'No stories available',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final currentUser = _currentUser;
    final currentStories = _currentUserStories;

    if (currentUser == null || currentStories.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            'No stories available',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final currentStory = currentStories[_currentStoryIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,

        // onTapDown: _onTapDown,
        // onTapUp: _onTapUp,
        // onLongPressStart: _onLongPressStart,
        // onLongPressEnd: _onLongPressEnd,
        // onTapUp: (details) {
        //   final screenWidth = MediaQuery.of(context).size.width;
        //   final tapX = details.globalPosition.dx;
        //
        //   if (tapX < screenWidth / 3) {
        //     _goToPreviousStory();
        //   } else if (tapX > screenWidth * 2 / 3) {
        //     _goToNextStory();
        //   }
        // },
        //
        // onLongPressStart: (_) {
        //   print("⏸ HOLD → PAUSE");
        //
        //   _progressController.stop();
        //   if (_isMusicInitialized) {
        //     _audioPlayer.pause();
        //   }
        //   setState(() {
        //     _isPaused = true;
        //   });
        // },
        //
        // onLongPressEnd: (_) {
        //   print("▶ RELEASE → RESUME");
        //
        //   setState(() {
        //     _isPaused = false;
        //   });
        //
        //   _progressController.forward();
        //   if (_isMusicInitialized) {
        //     _audioPlayer.play();
        //   }
        // },
        // ✅ IMMEDIATE PAUSE (finger down)
        onTapDown: (details) {
          print("⏸ TAP DOWN → PAUSE");

          _progressController.stop();
          if (_isMusicInitialized) {
            _audioPlayer.pause();
          }

          setState(() {
            _isPaused = true;
          });
        },

        // ❌ DON'T navigate here
        // onTap: null,

        // ✅ HANDLE TAP RELEASE (navigate OR resume)
        onTapUp: (details) {
          print("▶ TAP UP");

          final screenWidth = MediaQuery.of(context).size.width;
          final tapX = details.globalPosition.dx;

          setState(() {
            _isPaused = false;
          });

          // Resume first
          _progressController.forward();
          if (_isMusicInitialized) {
            _audioPlayer.play();
          }

          // Then decide navigation
          if (tapX < screenWidth / 3) {
            _goToPreviousStory();
          } else if (tapX > screenWidth * 2 / 3) {
            _goToNextStory();
          }
        },

        // ✅ HANDLE CANCEL (finger slide out)
        onTapCancel: () {
          print("▶ TAP CANCEL → RESUME");

          setState(() {
            _isPaused = false;
          });

          _progressController.forward();
          if (_isMusicInitialized) {
            _audioPlayer.play();
          }
        },

        child: Stack(
          fit: StackFit.expand,
          children: [
            // Story content
            _StoryContent(
              story: currentStory,
              isPaused: _isPaused,
              onVideoInitialized: _onVideoInitialized,
              onVideoComplete: _onVideoComplete,
              onMediaLoaded: () {
                _isMediaLoaded = true;
                _checkAndStartTimer();
                // Initialize music after media is loaded
                _initializeMusic();
              },
            ),

            // Location chip - top left (opens Google Maps on tap)
            if (currentStory.hasLocation)
              Positioned(
                top: MediaQuery.of(context).padding.top + 90.h,
                left: 16.w,
                child: _StoryLocationChip(
                  label: currentStory.locationAddress!,
                  lat: currentStory.locationLat!,
                  lng: currentStory.locationLng!,
                ),
              ),

            // Top gradient overlay
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 150.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                  ),
                ),
              ),
            ),

            // Progress bars and header
            Positioned(
              top: MediaQuery.of(context).padding.top + 10.h,
              left: 16.w,
              right: 16.w,
              child: Column(
                children: [
                  // Progress bars for current user's stories
                  Row(
                    children: List.generate(
                      currentStories.length,
                      (index) => Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2.w),
                          child: _StoryProgressBar(
                            isActive: index == _currentStoryIndex,
                            isCompleted: index < _currentStoryIndex,
                            progress: index == _currentStoryIndex
                                ? _progressController
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // User info and close button
                  Row(
                    children: [
                      // User avatar
                      Container(
                        width: 36.w,
                        height: 36.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.w),
                        ),
                        child: ClipOval(
                          child: UserInitialsAvatar(
                            size: 36.w,
                            imageUrl: currentUser.userImage.isNotEmpty
                                ? currentUser.userImage
                                : null,
                            firstName: _parseNameFirst(currentUser.userName),
                            lastName: _parseNameLast(currentUser.userName),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),

                      // Username and time
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentUser.userName,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _getTimeAgo(currentStory.createdAt),
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Share button
                      // IconButton(
                      //   onPressed: () => _shareStory(currentStory),
                      //   icon: Icon(
                      //     Icons.share_outlined,
                      //     color: Colors.white,
                      //     size: 28.w,
                      //   ),
                      // ),
                      IconButton(
                        onPressed: () {
                          final currentStory = _currentStory;
                          if (currentStory != null) {
                            _shareStory(currentStory);
                          }
                        },
                        icon: Icon(
                          Icons.share_outlined,
                          color: Colors.white,
                          size: 28.w,
                        ),
                      ),

                      if (_canDownloadStory(currentStory))
                        IconButton(
                          onPressed: () => _downloadStory(currentStory),
                          icon: Icon(
                            Icons.download_outlined,
                            color: Colors.white,
                            size: 28.w,
                          ),
                        ),

                      // Delete button (only for user's own stories)
                      if (_currentUserId != null &&
                          currentStory.creator?.userId == _currentUserId)
                        IconButton(
                          onPressed: () => _showDeleteConfirmation(context),
                          icon: Icon(
                            Icons.delete_outline,
                            color: Colors.white,
                            size: 28.w,
                          ),
                        ),

                      // Close button
                      IconButton(
                        onPressed: _exitStories,
                        icon: Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 28.w,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Music player bar (Audius track only — not recorded audio stories)
            if (!currentStory.isAudioStory &&
                currentStory.trackId != null &&
                currentStory.trackId!.isNotEmpty &&
                currentStory.songs != null &&
                currentStory.songs!.isNotEmpty)
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 80.h,
                left: 0,
                right: 0,
                child: Center(
                  child: CreatePostMusicPlayerBar(
                    trackTitle: currentStory.songs!,
                    songImage: currentStory.songImage,
                    isPlaying: _isMusicInitialized && !_isPaused,
                  ),
                ),
              ),

            // Bottom content (title, description, hashtags)
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 20.h,
              left: 16.w,
              right: 16.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (currentStory.title.isNotEmpty)
                    Text(
                      currentStory.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            blurRadius: 10,
                            color: Colors.black.withOpacity(0.5),
                          ),
                        ],
                      ),
                    ),
                  if (currentStory.description.isNotEmpty) ...[
                    SizedBox(height: 8.h),
                    Text(
                      currentStory.description,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        shadows: [
                          Shadow(
                            blurRadius: 10,
                            color: Colors.black.withOpacity(0.5),
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (currentStory.hashtag != null &&
                      currentStory.hashtag!.isNotEmpty) ...[
                    SizedBox(height: 8.h),
                    Text(
                      currentStory.hashtag!,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        shadows: [
                          Shadow(
                            blurRadius: 10,
                            color: Colors.black.withOpacity(0.5),
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              bottom: 80.h,
              left: 0,
              right: 0,
              child: _buildReactionBar(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReactionBar() {
    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.4),
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: reactions.map((emoji) {
            return GestureDetector(
              onTap: () => _onReactionTap(emoji),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: Text(emoji, style: TextStyle(fontSize: 22.sp)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _onReactionTap(String emoji) {
    // final currentStory = _getCurrentStory();

    // 👉 Optional: pause story for smooth UX
    // _pauseStory();
    //
    // // 👉 API call (non-blocking)
    // sendReactionAPI(
    //   storyId: currentStory.id,
    //   reaction: emoji,
    // );

    // 👉 Show quick animation / feedback
    _showReactionAnimation(emoji);

    // 👉 Resume story after slight delay
    Future.delayed(Duration(milliseconds: 500), () {
      // _resumeStory();
    });
  }

  void _showReactionAnimation(String emoji) {
    OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) =>
          Center(child: Text(emoji, style: TextStyle(fontSize: 60))),
    );

    Overlay.of(context).insert(overlayEntry);

    Future.delayed(Duration(milliseconds: 700), () {
      overlayEntry.remove();
    });
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  /// Share the current story (uses deep link API when story has realPostId, like reel share)
  // Future<void> _shareStory(StoryModel story) async {
  //   try {
  //     String shareText;
  //     String subject = story.title.isNotEmpty ? story.title : 'Check out this story';
  //
  //     // Use deep link API when story is linked to a reel (realPostId)
  //     if (story.realPostId != null) {
  //       try {
  //         final reelProvider = di.sl<SocialReelProvider>();
  //         await reelProvider.shareReel(realPostId: story.realPostId!, status: true);
  //       } catch (e) {
  //         debugPrint('Story share API call failed: $e');
  //       }
  //       shareText = AppConstants.buildReelShareText(story.realPostId!, title: story.title.isNotEmpty ? story.title : null);
  //     } else {
  //       // Fallback: share with media URL when no realPostId
  //       final shareBuffer = StringBuffer();
  //       if (story.title.isNotEmpty) shareBuffer.writeln(story.title);
  //       if (story.description.isNotEmpty) shareBuffer.writeln(story.description);
  //       final storyUrl = story.hasVideo
  //           ? (story.videoUrl ?? story.displayImage)
  //           : story.displayImage;
  //       if (storyUrl.isNotEmpty) shareBuffer.writeln('\n$storyUrl');
  //       shareText = shareBuffer.toString().trim();
  //     }
  //
  //     await Share.share(shareText, subject: subject);
  //   } catch (e) {
  //     debugPrint('Error sharing story: $e');
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text('Failed to share story'),
  //           backgroundColor: Colors.red,
  //           duration: Duration(seconds: 2),
  //         ),
  //       );
  //     }
  //   }
  // }

  // Future<void> _shareStory(StoryModel story) async {
  //   try {
  //     _progressController.stop();
  //     await _audioPlayer.pause();
  //
  //     String shareText;
  //
  //     if (story.id != null) {
  //       shareText = AppConstants.buildReelShareText(
  //         story.id!,
  //         title: story.caption?.isNotEmpty == true ? story.caption : null,
  //       );
  //     } else if (story.image != null && story.image!.isNotEmpty) {
  //       shareText = story.image!;
  //     } else if (story.video != null && story.video!.isNotEmpty) {
  //       shareText = story.video!;
  //     } else {
  //       shareText = 'Check out this story';
  //     }
  //
  //     await ShareReelBottomSheet.show(
  //       context,
  //       shareText: shareText,
  //       realPostId: story.id,
  //       thumbnailUrl: story.image ?? '',
  //       title: story.caption?.isNotEmpty == true
  //           ? story.caption!
  //           : 'Story',
  //     );
  //
  //     _progressController.forward();
  //     await _audioPlayer.play();
  //   } catch (e) {
  //     debugPrint("Story Share Error: $e");
  //   }
  // }
  Future<void> _shareStory(StoryModel story) async {
    try {
      _progressController.stop();
      await _audioPlayer.pause();

      String shareText;

      final int? storyIdInt = int.tryParse(story.id);

      if (storyIdInt != null) {
        shareText = AppConstants.buildReelShareText(
          storyIdInt,
          title: story.title.isNotEmpty ? story.title : null,
        );
      } else if (story.displayImage.isNotEmpty) {
        shareText = story.displayImage;
      } else if (story.videoUrl != null && story.videoUrl!.isNotEmpty) {
        shareText = story.videoUrl!;
      } else {
        shareText = 'Check out this story';
      }

      await ShareReelBottomSheet.show(
        context,
        shareText: shareText,
        realPostId: storyIdInt, // ✅ fixed
        thumbnailUrl: story.displayImage.isNotEmpty ? story.displayImage : null,
        title: story.title.isNotEmpty ? story.title : 'Story',
      );

      _progressController.forward();
      await _audioPlayer.play();
    } catch (e) {
      debugPrint("Story Share Error: $e");
    }
  }

  /// Download the current story
  Future<void> _downloadStory(StoryModel story) async {
    try {
      // Determine if it's a video or image
      final bool isVideo = story.hasVideo;
      final String? mediaUrl = isVideo ? story.videoUrl : story.displayImage;

      if (mediaUrl == null || mediaUrl.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No media available to download')),
          );
        }
        return;
      }

      if (mounted) {
        final hasStorage = await PermissionHelper.instance
            .requestStorageForDownload(context, featureName: 'downloading');
        if (!hasStorage) return;
      }

      // Create cancel token for download
      final cancelToken = CancelToken();

      // Show download progress overlay with cancel button
      if (mounted) {
        DownloadProgressOverlay.show(context, cancelToken: cancelToken);
      }

      // Get download directory – mirror post download flow (gallery-visible)
      Directory? downloadDir;
      String? mediaType; // 'image' or 'video'

      if (Platform.isAndroid) {
        try {
          // Prefer DCIM so media shows up in gallery
          const dcimPath = '/storage/emulated/0/DCIM';
          final dcimDir = Directory(dcimPath);

          if (await dcimDir.exists()) {
            final appFolder = isVideo ? 'MrAmani_Videos' : 'MrAmani_Photos';
            downloadDir = Directory('$dcimPath/$appFolder');
            mediaType = isVideo ? 'video' : 'image';

            if (!await downloadDir.exists()) {
              downloadDir = await downloadDir.create(recursive: true);
            }
          } else {
            // Fallback: Pictures / Movies with app subfolder
            if (isVideo) {
              const moviesPath = '/storage/emulated/0/Movies';
              final moviesDir = Directory(moviesPath);
              if (await moviesDir.exists()) {
                downloadDir = Directory('$moviesPath/MrAmani');
                if (!await downloadDir.exists()) {
                  downloadDir = await downloadDir.create(recursive: true);
                }
              }
            } else {
              const picturesPath = '/storage/emulated/0/Pictures';
              final picturesDir = Directory(picturesPath);
              if (await picturesDir.exists()) {
                downloadDir = Directory('$picturesPath/MrAmani');
                if (!await downloadDir.exists()) {
                  downloadDir = await downloadDir.create(recursive: true);
                }
              }
            }

            mediaType = isVideo ? 'video' : 'image';
          }

          // Last fallback: app external storage
          if (downloadDir == null) {
            final externalDir = await getExternalStorageDirectory();
            if (externalDir != null) {
              downloadDir = Directory(
                '${externalDir.path}/${isVideo ? "Videos" : "Pictures"}',
              );
              if (!await downloadDir.exists()) {
                downloadDir = await downloadDir.create(recursive: true);
              }
            }
          }
        } catch (e) {
          debugPrint(
            'StoryViewPage._downloadStory: Error accessing gallery directories, using app storage: $e',
          );
          final externalDir = await getExternalStorageDirectory();
          if (externalDir != null) {
            downloadDir = Directory(
              '${externalDir.path}/${isVideo ? "Videos" : "Pictures"}',
            );
            if (!await downloadDir.exists()) {
              downloadDir = await downloadDir.create(recursive: true);
            }
          }
        }
      } else {
        // iOS – save into app documents; user can access via Files
        final appDocDir = await getApplicationDocumentsDirectory();
        downloadDir = Directory('${appDocDir.path}/Downloads');
        if (!await downloadDir.exists()) {
          downloadDir = await downloadDir.create(recursive: true);
        }
      }

      if (downloadDir == null) {
        if (mounted) {
          DownloadProgressOverlay.dismiss();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to access download directory'),
            ),
          );
        }
        return;
      }

      // Create file name – infer extension from URL
      final extension = isVideo
          ? (mediaUrl.contains('.mp4')
                ? '.mp4'
                : (mediaUrl.contains('.mov') ? '.mov' : '.mp4'))
          : (mediaUrl.contains('.jpg') || mediaUrl.contains('.jpeg')
                ? '.jpg'
                : (mediaUrl.contains('.png') ? '.png' : '.jpg'));

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'story_${story.id}_$timestamp$extension';
      final filePath = '${downloadDir.path}/$fileName';

      // Download the file using Dio for progress
      final dio = Dio();
      try {
        await dio.download(
          mediaUrl,
          filePath,
          cancelToken: cancelToken,
          onReceiveProgress: (received, total) {
            if (total != -1) {
              final progress = (received / total * 100).round();
              DownloadProgressOverlay.updateProgress(progress);
            }
          },
        );
      } on DioException catch (e) {
        if (e.type == DioExceptionType.cancel) {
          if (mounted) DownloadProgressOverlay.dismiss();
          return;
        }
        rethrow;
      }

      // Ensure overlay shows complete and will auto-dismiss (before watermarking)
      DownloadProgressOverlay.updateProgress(100);

      final file = File(filePath);
      if (!await file.exists()) {
        if (mounted) {
          DownloadProgressOverlay.dismiss();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to download story')),
          );
        }
        return;
      }

      // Apply watermark to the downloaded story media
      final File? watermarkedFile = await WatermarkUtil.applyWatermark(
        file,
        isVideo,
      );

      // Use watermarked file if available, otherwise use original
      final File finalFile = watermarkedFile ?? file;
      final String finalFilePath = finalFile.path;

      // Clean up the original file if watermarking created a new file
      if (watermarkedFile != null && watermarkedFile.path != filePath) {
        try {
          await file.delete();
          debugPrint(
            'StoryViewPage: Cleaned up original file after watermarking',
          );
        } catch (e) {
          debugPrint('StoryViewPage: Failed to clean up original file: $e');
        }
      }

      // Notify Android media scanner so file appears in gallery
      if (Platform.isAndroid) {
        try {
          // Standard media scanner broadcast
          await Process.run('am', [
            'broadcast',
            '-a',
            'android.intent.action.MEDIA_SCANNER_SCAN_FILE',
            '-d',
            'file://$finalFilePath',
          ]);

          // Also try user 0 (common on multi-user devices)
          await Process.run('am', [
            'broadcast',
            '-a',
            'android.intent.action.MEDIA_SCANNER_SCAN_FILE',
            '-d',
            'file://$finalFilePath',
            '--user',
            '0',
          ]);

          // As a final fallback, try a general media mount broadcast
          try {
            await Process.run('am', [
              'broadcast',
              '-a',
              'android.intent.action.MEDIA_MOUNTED',
              '-d',
              'file:///storage/emulated/0',
            ]);
          } catch (e) {
            debugPrint(
              'StoryViewPage._downloadStory: General media scan failed (likely expected on newer Android): $e',
            );
          }

          debugPrint(
            'StoryViewPage._downloadStory: Media scanner notified for file: $finalFilePath (type: $mediaType)',
          );
        } catch (e) {
          debugPrint(
            'StoryViewPage._downloadStory: Could not refresh media scanner: $e',
          );
        }
      }

      // Dismiss overlay and show success message with option to open
      if (mounted) {
        DownloadProgressOverlay.dismiss();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isVideo
                  ? 'Video saved to gallery successfully'
                  : 'Photo saved to gallery successfully',
            ),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () => OpenFile.open(finalFilePath),
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error downloading story: $e');
      if (mounted) {
        DownloadProgressOverlay.dismiss();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to download. Please try again.'),
          ),
        );
      }
    }
  }

  /// Show delete confirmation dialog
  Future<void> _showDeleteConfirmation(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          'Delete Story',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this story? This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await _deleteCurrentStory(context);
    }
  }

  /// Delete the current story
  Future<void> _deleteCurrentStory(BuildContext context) async {
    final currentStory = _currentStory;
    if (currentStory == null) return;

    final storyProvider = di.sl<StoryProvider>();

    // Pause the story timer
    _progressController.stop();
    // Stop music
    _stopMusic();
    setState(() {
      _isPaused = true;
    });

    try {
      await storyProvider.deleteStory(currentStory.id);

      if (!mounted) return;

      // Get current user story group
      final currentUserGroup = _allUserStories[_currentUserIndex];
      final updatedStories = List<StoryModel>.from(currentUserGroup.stories)
        ..removeWhere((story) => story.id == currentStory.id);

      // Update the user story group
      if (updatedStories.isEmpty) {
        // If no more stories for this user, remove the user group
        _allUserStories.removeAt(_currentUserIndex);

        if (_allUserStories.isEmpty) {
          // No more stories, exit
          _exitStories();
          return;
        }

        // Adjust current user index if needed
        if (_currentUserIndex >= _allUserStories.length) {
          _currentUserIndex = _allUserStories.length - 1;
        }
        _currentStoryIndex = 0;
      } else {
        // Update the user story group with remaining stories
        _allUserStories[_currentUserIndex] = UserStoryGroup(
          userId: currentUserGroup.userId,
          userName: currentUserGroup.userName,
          userImage: currentUserGroup.userImage,
          stories: updatedStories,
        );

        // Adjust story index if needed
        if (_currentStoryIndex >= updatedStories.length) {
          _currentStoryIndex = updatedStories.length - 1;
        }
      }

      // Resume or go to next story
      if (mounted) {
        setState(() {
          _isPaused = false;
        });
        _progressController.reset();
        _startStoryTimer();
      }
    } catch (e) {
      debugPrint('Error deleting story: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete story'),
            backgroundColor: Colors.red,
          ),
        );
        // Resume story on error
        setState(() {
          _isPaused = false;
        });
        _progressController.forward();
      }
    }
  }
}

class _StoryProgressBar extends StatelessWidget {
  const _StoryProgressBar({
    required this.isActive,
    required this.isCompleted,
    this.progress,
  });

  final bool isActive;
  final bool isCompleted;
  final AnimationController? progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2.r),
        color: Colors.white.withOpacity(0.3),
      ),
      child: isCompleted
          ? Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2.r),
                color: Colors.white,
              ),
            )
          : isActive && progress != null
          ? AnimatedBuilder(
              animation: progress!,
              builder: (context, child) {
                return FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress!.value,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2.r),
                      color: Colors.white,
                    ),
                  ),
                );
              },
            )
          : null,
    );
  }
}

class _StoryContent extends StatefulWidget {
  const _StoryContent({
    required this.story,
    this.onVideoInitialized,
    this.onVideoComplete,
    this.onMediaLoaded,
    this.isPaused = false,
  });

  final StoryModel story;
  final void Function(Duration duration)? onVideoInitialized;
  final VoidCallback? onVideoComplete;
  final VoidCallback? onMediaLoaded;
  final bool isPaused;

  @override
  State<_StoryContent> createState() => _StoryContentState();
}

class _StoryContentState extends State<_StoryContent> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _hasCalledComplete = false;

  @override
  void initState() {
    super.initState();
    _initializeMedia();
  }

  @override
  void didUpdateWidget(_StoryContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    debugPrint(
      '_StoryContent.didUpdateWidget: isPaused=${widget.isPaused}, _isVideoInitialized=$_isVideoInitialized',
    );

    // Handle pause/resume
    if (widget.isPaused != oldWidget.isPaused && _videoController != null) {
      debugPrint('_StoryContent.didUpdateWidget: Pause state changed');
      if (widget.isPaused) {
        _videoController!.pause();
      } else {
        _videoController!.play();
      }
    }

    // Ensure video is muted if music is present
    if (_videoController != null && _isVideoInitialized) {
      if (widget.story.trackId != null && widget.story.trackId!.isNotEmpty) {
        _videoController!.setVolume(0.0);
      }
      // Ensure video is playing if it should be (audio session changes from music might pause it)
      final isPlaying = _videoController!.value.isPlaying;
      debugPrint(
        '_StoryContent.didUpdateWidget: Video isPlaying=$isPlaying, isPaused=${widget.isPaused}',
      );
      if (!widget.isPaused && !isPlaying) {
        debugPrint('_StoryContent.didUpdateWidget: Starting video playback');
        _videoController!.play();
      }
    }

    // Handle story change
    if (widget.story.id != oldWidget.story.id) {
      debugPrint(
        '_StoryContent.didUpdateWidget: Story changed, reinitializing',
      );
      _disposeVideo();
      _hasCalledComplete = false;
      _initializeMedia();
    }
  }

  void _initializeMedia() {
    if (_showAsAudioStory) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onMediaLoaded?.call();
      });
      return;
    }
    if (widget.story.hasVideo && widget.story.videoUrl != null) {
      _initializeVideo();
    } else if (widget.story.displayImage.isNotEmpty) {
      // Image-only story — timer starts when image loads in build.
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onMediaLoaded?.call();
      });
    }
  }

  Future<void> _initializeVideo() async {
    final videoUrl = widget.story.videoUrl;
    if (videoUrl == null) return;

    // Check if music is present - if so, use mixWithOthers to prevent audio focus conflicts
    final hasMusic =
        widget.story.trackId != null && widget.story.trackId!.isNotEmpty;
    debugPrint(
      '_StoryContent: Initializing video: $videoUrl, hasMusic=$hasMusic',
    );

    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(videoUrl),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: hasMusic),
    );

    try {
      await _videoController!.initialize();

      if (!mounted) return;

      setState(() {
        _isVideoInitialized = true;
      });

      // Notify parent about video duration
      final duration = _videoController!.value.duration;
      debugPrint('_StoryContent: Video initialized, duration: $duration');
      widget.onVideoInitialized?.call(duration);

      // Mute video audio if music is present
      if (hasMusic) {
        _videoController!.setVolume(0.0);
      }

      // Notify that media is loaded
      widget.onMediaLoaded?.call();

      // Add listener for video completion
      _videoController!.addListener(_onVideoProgress);

      // Start playing if not paused
      // With mixWithOthers, video won't be paused by audio focus changes
      debugPrint(
        '_StoryContent: isPaused=${widget.isPaused}, hasMusic=$hasMusic',
      );
      if (!widget.isPaused) {
        _videoController!.play();
      }
    } catch (e) {
      debugPrint('_StoryContent: Error initializing video: $e');
      // Notify that media loading is complete (even on error) so timer can start
      if (mounted) {
        widget.onMediaLoaded?.call();
      }
    }
  }

  void _onVideoProgress() {
    if (_videoController == null || _hasCalledComplete) return;

    final position = _videoController!.value.position;
    final duration = _videoController!.value.duration;

    // Check if video has finished - but don't auto-advance since we use 5-second timer for all stories
    if (position >= duration && duration.inMilliseconds > 0) {
      _hasCalledComplete = true;
      debugPrint(
        '_StoryContent: Video completed, but letting 5-second timer control story progression',
      );
      // widget.onVideoComplete?.call(); // Commented out to let timer control progression
    }
  }

  void _disposeVideo() {
    _videoController?.removeListener(_onVideoProgress);
    _videoController?.dispose();
    _videoController = null;
    _isVideoInitialized = false;
  }

  @override
  void deactivate() {
    _videoController?.pause();
    super.deactivate();
  }

  @override
  void dispose() {
    _disposeVideo();
    super.dispose();
  }

  Color? _parseHexColor(String? hex) {
    if (hex == null || !hex.startsWith('#') || hex.length < 7) return null;
    try {
      final h = hex.substring(1);
      final value = h.length == 8
          ? int.parse(h, radix: 16)
          : int.parse('FF$h', radix: 16);
      return Color(value);
    } catch (_) {
      return null;
    }
  }

  bool get _showAsAudioStory =>
      widget.story.isAudioStory ||
      AudioPostUtils.isAudioPost(
        songImage: widget.story.songImage,
        postType: widget.story.postType,
        songs: widget.story.songs,
        videoUrls: widget.story.videoUrls,
        imageUrls: widget.story.images,
      ) ||
      (widget.story.audioPlaybackUrl != null && !widget.story.hasVideo);

  @override
  Widget build(BuildContext context) {
    if (_showAsAudioStory) {
      return _buildAudioStoryContent();
    }

    // Check if this is a video story
    if (widget.story.hasVideo && widget.story.videoUrl != null) {
      return _buildVideoContent();
    }

    // Otherwise show image
    return _buildImageContent();
  }

  Widget _buildAudioStoryContent() {
    final bgColor = AudioPostUtils.parseBackgroundColor(widget.story.songImage);
    final textOverlayUrl = widget.story.images.isNotEmpty
        ? widget.story.images.first
        : null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onMediaLoaded?.call();
    });

    return Container(
      color: bgColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (textOverlayUrl != null && textOverlayUrl.isNotEmpty)
            Image.network(
              textOverlayUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.mic_rounded,
                  size: 64.sp,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 24.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 32.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(14, (index) {
                    final heights = [
                      12.0,
                      18.0,
                      10.0,
                      22.0,
                      14.0,
                      20.0,
                      16.0,
                      24.0,
                      12.0,
                      18.0,
                      10.0,
                      20.0,
                      14.0,
                      16.0,
                    ];
                    return Padding(
                      padding: EdgeInsets.only(right: index < 13 ? 4.w : 0),
                      child: Container(
                        width: 12.w,
                        height: heights[index].h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(3.r),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVideoContent() {
    if (!_isVideoInitialized || _videoController == null) {
      return Container(
        color: Colors.black,
        child: const Center(child: ThemedLoader(useLightColor: true)),
      );
    }

    return Container(
      color: Colors.black,
      child: Center(
        child: AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: VideoPlayer(_videoController!),
        ),
      ),
    );
  }

  Widget _buildImageContent() {
    final imageUrl = widget.story.displayImage;

    if (imageUrl.isEmpty) {
      if (_showAsAudioStory) {
        return _buildAudioStoryContent();
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onMediaLoaded?.call();
      });
      return Container(
        color: Colors.grey[900],
        child: Center(
          child: Icon(
            Icons.image_not_supported,
            color: Colors.grey[600],
            size: 64.w,
          ),
        ),
      );
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.contain,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          // Image loaded - notify parent
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onMediaLoaded?.call();
          });
          return child;
        }
        return Container(
          color: Colors.grey[900],
          child: const Center(child: ThemedLoader(useLightColor: true)),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        if (_showAsAudioStory || widget.story.audioPlaybackUrl != null) {
          return _buildAudioStoryContent();
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          widget.onMediaLoaded?.call();
        });
        return Container(
          color: Colors.grey[900],
          child: Center(
            child: Icon(
              Icons.error_outline,
              color: Colors.grey[600],
              size: 64.w,
            ),
          ),
        );
      },
    );
  }
}

/// Location chip for story view - opens Google Maps on tap
class _StoryLocationChip extends StatelessWidget {
  const _StoryLocationChip({
    required this.label,
    required this.lat,
    required this.lng,
  });

  final String label;
  final double lat;
  final double lng;

  Future<void> _openInGoogleMaps(BuildContext context) async {
    final hasLocation = await PermissionHelper.instance.checkLocationForFeature(
      context,
      featureName: 'opening story location',
    );
    if (!hasLocation) return;

    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: PermissionHelper.instance.isLocationPermissionAllowed(),
      builder: (context, snapshot) {
        if (snapshot.data != true) {
          return const SizedBox.shrink();
        }

        return GestureDetector(
          onTap: () => _openInGoogleMaps(context),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: Colors.white,
                  size: 18.sp,
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    LocationAddressFormatter.formatForDisplay(label),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
