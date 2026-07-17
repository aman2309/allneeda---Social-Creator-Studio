import 'dart:async';
import 'dart:convert';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart' as di;
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/widgets/create_post_music_player_bar.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/story/story_content.dart';
import 'package:mr_amani_customer_app/core/presentation/pages/social/story/story_progress_bar.dart';
import 'package:mr_amani_customer_app/core/services/audius_service.dart';
import 'package:mr_amani_customer_app/core/services/global_feed_playback.dart';
import 'package:mr_amani_customer_app/core/utils/location_address_formatter.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/features/social_reels/data/models/story_model.dart';
import 'package:mr_amani_customer_app/features/social_reels/presentation/providers/story_provider.dart';
import 'package:mr_amani_customer_app/core/widgets/user_initials_avatar.dart';
import 'package:mr_amani_customer_app/core/services/permission_helper.dart';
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
            StoryContent(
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
                          child: StoryProgressBar(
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
